USE SocialMedia;
GO

CREATE OR ALTER TRIGGER trg_PreventSelfLike
ON Likes
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN Posts p
            ON i.post_id = p.post_id
        WHERE i.user_id = p.user_id
    )
    BEGIN
        THROW 50001, 'Kullanıcı kendi gönderisini beğenemez.', 1;
    END;
END;
GO