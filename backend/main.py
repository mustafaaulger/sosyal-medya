from typing import Optional
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from database import get_connection

# uvicorn main:app --reload --port 8000
# cloudflared tunnel --url http://127.0.0.1:8000 --protocol http2
app = FastAPI(title="Social Media API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class RegisterRequest(BaseModel):
    username: str
    email: str
    password: str


class LoginRequest(BaseModel):
    email: str
    password: str


class PostCreate(BaseModel):
    user_id: int
    content: str
    image_url: Optional[str] = None


class LikeCreate(BaseModel):
    user_id: int
    post_id: int


class FollowCreate(BaseModel):
    follower_id: int
    following_id: int


@app.get("/")
def root():
    return {"status": "ok", "message": "Social Media API calisiyor"}


@app.post("/register", status_code=201)
def register_user(req: RegisterRequest):
    conn = None
    try:
        username = req.username.strip()
        email = req.email.strip().lower()
        password = req.password

        if not username or not email or not password:
            raise HTTPException(
                status_code=400,
                detail="Kullanıcı adı, e-posta ve şifre boş bırakılamaz.",
            )

        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute(
            """
            INSERT INTO Users (username, email, password_hash)
            OUTPUT INSERTED.user_id, INSERTED.username, INSERTED.email, INSERTED.created_date
            VALUES (?, ?, ?)
            """,
            (username, email, password),
        )
        created = cursor.fetchone()
        conn.commit()
        conn.close()

        return {
            "message": "Kayıt başarılı",
            "user_id": created.user_id,
            "username": created.username,
            "email": created.email,
            "created_date": str(created.created_date),
        }
    except HTTPException:
        if conn:
            conn.rollback()
            conn.close()
        raise
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        err_msg = str(e).lower()
        if "unique" in err_msg or "duplicate" in err_msg:
            raise HTTPException(
                status_code=400,
                detail="Bu kullanıcı adı veya e-posta adresi zaten kullanımda.",
            )
        raise HTTPException(status_code=400, detail=str(e))


@app.post("/login")
def login_user(req: LoginRequest):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT user_id, username, email, password_hash, created_date
            FROM Users
            WHERE LOWER(LTRIM(RTRIM(email))) = LOWER(?)
            """,
            (req.email.strip(),),
        )
        user = cursor.fetchone()
        conn.close()

        if not user:
            raise HTTPException(
                status_code=401,
                detail="Bu e-posta ile kayıtlı kullanıcı bulunamadı.",
            )

        if user.password_hash != req.password:
            raise HTTPException(status_code=401, detail="Şifre hatalı.")

        return {
            "user_id": user.user_id,
            "username": user.username,
            "email": user.email,
            "created_date": str(user.created_date),
        }
    except HTTPException:
        if conn:
            conn.close()
        raise
    except Exception as e:
        if conn:
            conn.close()
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/users")
def get_users():
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(
            "SELECT user_id, username, email, created_date FROM Users ORDER BY user_id"
        )
        rows = cursor.fetchall()
        conn.close()

        return [
            {
                "user_id": row.user_id,
                "username": row.username,
                "email": row.email,
                "created_date": str(row.created_date),
            }
            for row in rows
        ]
    except Exception as e:
        if conn:
            conn.close()
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/profile/{user_id}")
def get_user_profile(user_id: int):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute(
            "SELECT user_id, username, email, created_date FROM Users WHERE user_id = ?",
            (user_id,),
        )
        user = cursor.fetchone()
        if not user:
            conn.close()
            raise HTTPException(status_code=404, detail="Kullanıcı bulunamadı.")

        cursor.execute("SELECT COUNT(*) FROM Posts WHERE user_id = ?", (user_id,))
        post_count = cursor.fetchone()[0]

        cursor.execute(
            "SELECT COUNT(*) FROM Followers WHERE following_id = ?", (user_id,)
        )
        follower_count = cursor.fetchone()[0]

        cursor.execute(
            "SELECT COUNT(*) FROM Followers WHERE follower_id = ?", (user_id,)
        )
        following_count = cursor.fetchone()[0]

        cursor.execute(
            """
            SELECT post_id, content, image_url, created_date
            FROM Posts
            WHERE user_id = ?
            ORDER BY created_date DESC, post_id DESC
            """,
            (user_id,),
        )
        my_posts = [
            {
                "post_id": r.post_id,
                "content": r.content,
                "image_url": r.image_url,
                "created_date": str(r.created_date),
            }
            for r in cursor.fetchall()
        ]

        conn.close()

        return {
            "user_id": user.user_id,
            "username": user.username,
            "email": user.email,
            "created_date": str(user.created_date),
            "post_count": post_count,
            "follower_count": follower_count,
            "following_count": following_count,
            "posts": my_posts,
        }
    except HTTPException:
        if conn:
            conn.close()
        raise
    except Exception as e:
        if conn:
            conn.close()
        raise HTTPException(status_code=500, detail=str(e))


# ==========================================
# GÖNDERİ, BEĞENİ, TAKİP VE AKIŞ UÇLARI
# ==========================================
@app.get("/posts")
def get_posts():
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT
                p.post_id,
                p.user_id,
                u.username,
                p.content,
                p.image_url,
                p.created_date
            FROM Posts p
            INNER JOIN Users u ON p.user_id = u.user_id
            ORDER BY p.created_date DESC, p.post_id DESC
            """
        )
        rows = cursor.fetchall()
        conn.close()

        return [
            {
                "post_id": row.post_id,
                "user_id": row.user_id,
                "username": row.username,
                "content": row.content,
                "image_url": row.image_url,
                "created_date": str(row.created_date),
            }
            for row in rows
        ]
    except Exception as e:
        if conn:
            conn.close()
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/posts", status_code=201)
def create_post(post: PostCreate):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO Posts (user_id, content, image_url)
            OUTPUT INSERTED.post_id, INSERTED.created_date
            VALUES (?, ?, ?)
            """,
            (post.user_id, post.content, post.image_url),
        )
        created = cursor.fetchone()
        conn.commit()
        conn.close()

        return {
            "message": "Gonderi basariyla eklendi",
            "post_id": created.post_id,
            "user_id": post.user_id,
            "content": post.content,
            "image_url": post.image_url,
            "created_date": str(created.created_date),
        }
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        raise HTTPException(status_code=400, detail=str(e))


@app.delete("/posts/{post_id}", status_code=200)
def delete_post(post_id: int):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("SELECT post_id FROM Posts WHERE post_id = ?", (post_id,))
        existing = cursor.fetchone()
        if not existing:
            conn.close()
            raise HTTPException(status_code=404, detail="Gönderi bulunamadı.")

        cursor.execute("DELETE FROM Likes WHERE post_id = ?", (post_id,))
        cursor.execute("DELETE FROM Posts WHERE post_id = ?", (post_id,))
        conn.commit()
        conn.close()

        return {"message": "Gönderi başarıyla silindi", "post_id": post_id}
    except HTTPException:
        if conn:
            conn.rollback()
            conn.close()
        raise
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        raise HTTPException(status_code=400, detail=str(e))


@app.post("/likes", status_code=201)
def create_like(like: LikeCreate):
    conn = None
    try:
        conn = get_connection()

        insert_cursor = conn.cursor()
        insert_cursor.execute(
            "INSERT INTO Likes (user_id, post_id) VALUES (?, ?)",
            (like.user_id, like.post_id),
        )
        insert_cursor.close()

        select_cursor = conn.cursor()
        select_cursor.execute(
            """
            SELECT TOP 1 like_id
            FROM Likes
            WHERE user_id = ? AND post_id = ?
            ORDER BY like_id DESC
            """,
            (like.user_id, like.post_id),
        )
        row = select_cursor.fetchone()
        select_cursor.close()

        conn.commit()
        conn.close()

        return {
            "message": "Begeni eklendi",
            "like_id": row[0] if row else None,
            "user_id": like.user_id,
            "post_id": like.post_id,
        }
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        raise HTTPException(status_code=400, detail=str(e))


@app.delete("/likes", status_code=200)
def delete_like(user_id: int, post_id: int):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(
            "DELETE FROM Likes WHERE user_id = ? AND post_id = ?",
            (user_id, post_id),
        )
        deleted_count = cursor.rowcount
        conn.commit()
        conn.close()

        if deleted_count == 0:
            raise HTTPException(status_code=404, detail="Beğeni kaydı bulunamadı.")

        return {
            "message": "Beğeni geri çekildi",
            "user_id": user_id,
            "post_id": post_id,
        }
    except HTTPException:
        if conn:
            conn.rollback()
            conn.close()
        raise
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        raise HTTPException(status_code=400, detail=str(e))


@app.post("/follows", status_code=201)
def create_follow(follow: FollowCreate):
    conn = None
    try:
        conn = get_connection()

        insert_cursor = conn.cursor()
        insert_cursor.execute(
            "INSERT INTO Followers (follower_id, following_id) VALUES (?, ?)",
            (follow.follower_id, follow.following_id),
        )
        insert_cursor.close()

        select_cursor = conn.cursor()
        select_cursor.execute(
            """
            SELECT TOP 1 follow_id
            FROM Followers
            WHERE follower_id = ? AND following_id = ?
            ORDER BY follow_id DESC
            """,
            (follow.follower_id, follow.following_id),
        )
        row = select_cursor.fetchone()
        select_cursor.close()

        conn.commit()
        conn.close()

        return {
            "message": "Takip islemi basarili",
            "follow_id": row[0] if row else None,
            "follower_id": follow.follower_id,
            "following_id": follow.following_id,
        }
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        raise HTTPException(status_code=400, detail=str(e))


@app.get("/feed/{user_id}")
def get_following_feed(user_id: int):
    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_GetFollowingFeed @UserId = ?", (user_id,))
        rows = cursor.fetchall()
        conn.close()

        return [
            {
                "post_id": row.post_id,
                "author_username": row.author_username,
                "content": row.content,
                "image_url": row.image_url,
                "created_date": str(row.created_date),
            }
            for row in rows
        ]
    except Exception as e:
        if conn:
            conn.close()
        raise HTTPException(status_code=500, detail=str(e))