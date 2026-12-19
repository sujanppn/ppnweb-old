--======= 20-Apr-2018=========
CREATE TYPE UT_InviteesList AS TABLE
(
	InviteeId		INT
	,InviteeType 	VARCHAR(2)
);

/*CREATE TYPE UT_EventDates AS TABLE
(
	StartDate		DATETIME
	,EndDate 		DATETIME
);*/ -- already exists

CREATE TYPE UT_EmailInvitees AS TABLE
(
	InviteeEmail VARCHAR(300)
);

CREATE TYPE UT_EventCoaches AS TABLE
(
	CoachId INT
);