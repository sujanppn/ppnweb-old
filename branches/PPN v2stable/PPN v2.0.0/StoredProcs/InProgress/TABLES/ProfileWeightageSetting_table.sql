
/****** Object:  Table [dbo].[ProfileWeightageSetting]    Script Date: 1/22/2018 1:29:57 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ProfileWeightageSetting](
	[ProfileWeightageSettingId] [int] IDENTITY(1,1) NOT NULL,
	[DisplayName] [varchar](200) NOT NULL,
	[RefTable] [varchar](50) NOT NULL,
	[RefColumn] [varchar](50) NULL,
	[RefCheckType] [varchar](10) NOT NULL,
	[Percent] [tinyint] NOT NULL,
	[UserType] [varchar](10) NOT NULL,
	[Action] [varchar](200) NULL,
	[LookupName] [varchar](200) NULL,
 CONSTRAINT [PK_ProfileWeightageSetting] PRIMARY KEY CLUSTERED 
(
	[ProfileWeightageSettingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


IF NOT EXISTS(SELECT 1 FROM ProfileWeightageSetting)
INSERT INTO ProfileWeightageSetting (DisplayName, RefTable, RefColumn, RefCheckType, [Percent], UserType, LookupName)
VALUES
('Personal Information', 'UserInfo', NULL, 'row', 40, 'PL', 'register'),
('Profile Image', 'UserProfile', 'UserProfileImage', 'column', 5, 'PL', 'profileimage'),
('Height', 'UserProfile', 'Height', 'column', 5, 'PL', 'height'),
('Weight', 'UserProfile', 'Weight', 'column', 5, 'PL', 'weight'),
('Sports Information', 'PlayerDominantSide', NULL, 'row', 20, 'PL', 'sportsinformation'),
('Family Information', 'FamilyInfo', NULL, 'row', 5, 'PL', 'familyinformation'),
('Address', 'Address', NULL, 'row',	10, 'PL', 'address'),
('Documents', 'UserDoc', NULL, 'row', 5, 'PL', 'documents'),
('Academic Info', 'AcademicInfo', NULL, 'row', 5, 'PL', 'academicinfo');


