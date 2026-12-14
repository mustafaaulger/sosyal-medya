USE SocialMedia;
GO

INSERT INTO Users (username, email, password_hash)
VALUES
    ('ahmet_yilmaz', 'ahmet@gmail.com', '12345_ahmet'),
    ('zeynep_kaya333', 'zeynep@gmail.com', '67890_zeynep'),
    ('mert_demir111', 'mert@gmail.com', '11223_mert');
GO

INSERT INTO Posts (user_id, content, image_url)
VALUES
    (1, 'Bugun veritabanı tasarımı uzerinde çalısıyoruz.', NULL),
    (2, 'Yeni proje mimarimizi tamamladık, harika gidiyor!', ''),
    (3, 'Hafta sonu kodlama ve test günü.', NULL);
GO

INSERT INTO Followers (follower_id, following_id)
VALUES
    (2, 1),
    (2, 3),
    (1, 2);
GO

INSERT INTO Likes (user_id, post_id)
VALUES
    (2, 1),
    (1, 2);
GO