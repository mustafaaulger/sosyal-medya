USE SocialMedia;
GO

CREATE OR ALTER PROCEDURE sp_GetFollowingFeed
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.post_id,
        u.username AS author_username,
        p.content,
        p.image_url,
        p.created_date
    FROM Posts p
    INNER JOIN Followers f
        ON p.user_id = f.following_id
    INNER JOIN Users u
        ON p.user_id = u.user_id
    WHERE f.follower_id = @UserId
    ORDER BY p.created_date DESC, p.post_id DESC;
END;
GO

----kullanıcıların uygulamanın sık sık yapacağı işlemlerin tek bir paramtere haline getirilmesi