CREATE DATABASE SocialMedia;
GO

USE SocialMedia;
GO

CREATE TABLE Users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL UNIQUE,
    email NVARCHAR(100) NOT NULL UNIQUE,
    password_hash NVARCHAR(255) NOT NULL,
    created_date DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Posts (
    post_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    content NVARCHAR(MAX) NOT NULL,
    image_url NVARCHAR(500) NULL,
    created_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Posts_Users FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT CHK_Posts_Content_NotEmpty CHECK (LEN(LTRIM(RTRIM(content))) > 0)
);
GO

CREATE TABLE Likes (
    like_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Likes_Users FOREIGN KEY (user_id)
        REFERENCES Users(user_id),
    CONSTRAINT FK_Likes_Posts FOREIGN KEY (post_id)
        REFERENCES Posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT UQ_Likes_User_Post UNIQUE (user_id, post_id)
);
GO

CREATE TABLE Followers (
    follow_id INT IDENTITY(1,1) PRIMARY KEY,
    follower_id INT NOT NULL,
    following_id INT NOT NULL,
    created_date DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Followers_Follower FOREIGN KEY (follower_id)
        REFERENCES Users(user_id),
    CONSTRAINT FK_Followers_Following FOREIGN KEY (following_id)
        REFERENCES Users(user_id),
    CONSTRAINT UQ_Followers_Pair UNIQUE (follower_id, following_id),
    CONSTRAINT CHK_Self_Follow CHECK (follower_id <> following_id)
);
GO