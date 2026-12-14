USE SocialMedia;
GO


BEGIN TRY
    BEGIN TRANSACTION;

        INSERT INTO Followers (follower_id, following_id)
        VALUES (3, 1);

        INSERT INTO Likes (user_id, post_id)
        VALUES (3, 1);

    COMMIT TRANSACTION;
    PRINT 'Islem basariyla tamamlandi ve COMMIT edildi.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'Hata olustu, tum islemler ROLLBACK ile geri alindi: ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    BEGIN TRANSACTION;

        INSERT INTO Followers (follower_id, following_id)
        VALUES (2, 3);

        
        INSERT INTO Likes (user_id, post_id)
        VALUES (2, 9999);

    COMMIT TRANSACTION;
    PRINT 'Islem basariyla tamamlandi ve COMMIT edildi.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'Hata olustu, tum islemler ROLLBACK ile geri alindi: ' + ERROR_MESSAGE();
END CATCH;
GO


SELECT *
FROM Followers
WHERE follower_id = 2 AND following_id = 3;
GO