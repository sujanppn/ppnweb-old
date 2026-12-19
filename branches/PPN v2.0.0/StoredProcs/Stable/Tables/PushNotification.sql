CREATE TABLE [dbo].[MobileDevice](
[MobileDeviceId] [int] PRIMARY KEY IDENTITY(1,1) NOT NULL,
[UserId] [int] FOREIGN KEY REFERENCES UserInfo(UserId) NOT NULL,
[SmartphonePlatform] [nvarchar](max) NULL,
[PushNotificationsRegistrationId] [nvarchar](max) NULL,
[Active] [bit] NOT NULL,
[CreatedDate] [datetime] NULL,
[UpdatedDate] [datetime] NULL,
[DeviceId] [nvarchar](max) NULL
)

GO

CREATE TABLE [dbo].[PushNotification](
[PushNotificationId] [int] PRIMARY KEY IDENTITY(1,1) NOT NULL,
[MobileDeviceId] [int] FOREIGN KEY REFERENCES MobileDevice([MobileDeviceId]) NOT NULL,
[Message] [nvarchar](max) NULL,
[Status] [int] NOT NULL,
[CreatedDate] [datetime] NOT NULL,
[UpdatedDate] [datetime] NOT NULL,
[Description] [nvarchar](max) NULL
)

GO