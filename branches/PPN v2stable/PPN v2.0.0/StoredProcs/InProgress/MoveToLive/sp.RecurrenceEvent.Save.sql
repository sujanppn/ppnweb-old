/*
-- FOR Event Individual insert
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.RecurrenceEvent.Save]
	@ActionType = 'ADD'
	,@EventMetaId = 0
	,@AgeGroupId =13
	,@OwnerOrganizationId  = 56
	,@RequestingUserId  = 730
	,@SeasonId = 1315
	,@EventTypeId  = 12
	,@EventDates = '<ArrayOfRecurringEventDates><RecurringEventDates><StartDate>2017-08-30T06:00:00Z</StartDate><EndDate>2017-08-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-08-31T06:00:00Z</StartDate><EndDate>2017-08-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-01T06:00:00Z</StartDate><EndDate>2017-09-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-02T06:00:00Z</StartDate><EndDate>2017-09-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-03T06:00:00Z</StartDate><EndDate>2017-09-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-04T06:00:00Z</StartDate><EndDate>2017-09-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-05T06:00:00Z</StartDate><EndDate>2017-09-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-06T06:00:00Z</StartDate><EndDate>2017-09-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-07T06:00:00Z</StartDate><EndDate>2017-09-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-08T06:00:00Z</StartDate><EndDate>2017-09-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-09T06:00:00Z</StartDate><EndDate>2017-09-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-10T06:00:00Z</StartDate><EndDate>2017-09-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-11T06:00:00Z</StartDate><EndDate>2017-09-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-12T06:00:00Z</StartDate><EndDate>2017-09-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-13T06:00:00Z</StartDate><EndDate>2017-09-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-14T06:00:00Z</StartDate><EndDate>2017-09-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-15T06:00:00Z</StartDate><EndDate>2017-09-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-16T06:00:00Z</StartDate><EndDate>2017-09-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-17T06:00:00Z</StartDate><EndDate>2017-09-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-18T06:00:00Z</StartDate><EndDate>2017-09-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-19T06:00:00Z</StartDate><EndDate>2017-09-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-20T06:00:00Z</StartDate><EndDate>2017-09-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-21T06:00:00Z</StartDate><EndDate>2017-09-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-22T06:00:00Z</StartDate><EndDate>2017-09-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-23T06:00:00Z</StartDate><EndDate>2017-09-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-24T06:00:00Z</StartDate><EndDate>2017-09-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-25T06:00:00Z</StartDate><EndDate>2017-09-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-26T06:00:00Z</StartDate><EndDate>2017-09-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-27T06:00:00Z</StartDate><EndDate>2017-09-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-28T06:00:00Z</StartDate><EndDate>2017-09-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-29T06:00:00Z</StartDate><EndDate>2017-09-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-09-30T06:00:00Z</StartDate><EndDate>2017-09-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-01T06:00:00Z</StartDate><EndDate>2017-10-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-02T06:00:00Z</StartDate><EndDate>2017-10-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-03T06:00:00Z</StartDate><EndDate>2017-10-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-04T06:00:00Z</StartDate><EndDate>2017-10-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-05T06:00:00Z</StartDate><EndDate>2017-10-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-06T06:00:00Z</StartDate><EndDate>2017-10-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-07T06:00:00Z</StartDate><EndDate>2017-10-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-08T06:00:00Z</StartDate><EndDate>2017-10-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-09T06:00:00Z</StartDate><EndDate>2017-10-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-10T06:00:00Z</StartDate><EndDate>2017-10-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-11T06:00:00Z</StartDate><EndDate>2017-10-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-12T06:00:00Z</StartDate><EndDate>2017-10-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-13T06:00:00Z</StartDate><EndDate>2017-10-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-14T06:00:00Z</StartDate><EndDate>2017-10-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-15T06:00:00Z</StartDate><EndDate>2017-10-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-16T06:00:00Z</StartDate><EndDate>2017-10-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-17T06:00:00Z</StartDate><EndDate>2017-10-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-18T06:00:00Z</StartDate><EndDate>2017-10-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-19T06:00:00Z</StartDate><EndDate>2017-10-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-20T06:00:00Z</StartDate><EndDate>2017-10-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-21T06:00:00Z</StartDate><EndDate>2017-10-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-22T06:00:00Z</StartDate><EndDate>2017-10-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-23T06:00:00Z</StartDate><EndDate>2017-10-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-24T06:00:00Z</StartDate><EndDate>2017-10-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-25T06:00:00Z</StartDate><EndDate>2017-10-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-26T06:00:00Z</StartDate><EndDate>2017-10-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-27T06:00:00Z</StartDate><EndDate>2017-10-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-28T06:00:00Z</StartDate><EndDate>2017-10-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-29T06:00:00Z</StartDate><EndDate>2017-10-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-30T06:00:00Z</StartDate><EndDate>2017-10-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-10-31T06:00:00Z</StartDate><EndDate>2017-10-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-01T06:00:00Z</StartDate><EndDate>2017-11-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-02T06:00:00Z</StartDate><EndDate>2017-11-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-03T06:00:00Z</StartDate><EndDate>2017-11-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-04T06:00:00Z</StartDate><EndDate>2017-11-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-05T06:00:00Z</StartDate><EndDate>2017-11-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-06T06:00:00Z</StartDate><EndDate>2017-11-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-07T06:00:00Z</StartDate><EndDate>2017-11-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-08T06:00:00Z</StartDate><EndDate>2017-11-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-09T06:00:00Z</StartDate><EndDate>2017-11-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-10T06:00:00Z</StartDate><EndDate>2017-11-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-11T06:00:00Z</StartDate><EndDate>2017-11-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-12T06:00:00Z</StartDate><EndDate>2017-11-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-13T06:00:00Z</StartDate><EndDate>2017-11-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-14T06:00:00Z</StartDate><EndDate>2017-11-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-15T06:00:00Z</StartDate><EndDate>2017-11-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-16T06:00:00Z</StartDate><EndDate>2017-11-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-17T06:00:00Z</StartDate><EndDate>2017-11-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-18T06:00:00Z</StartDate><EndDate>2017-11-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-19T06:00:00Z</StartDate><EndDate>2017-11-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-20T06:00:00Z</StartDate><EndDate>2017-11-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-21T06:00:00Z</StartDate><EndDate>2017-11-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-22T06:00:00Z</StartDate><EndDate>2017-11-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-23T06:00:00Z</StartDate><EndDate>2017-11-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-24T06:00:00Z</StartDate><EndDate>2017-11-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-25T06:00:00Z</StartDate><EndDate>2017-11-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-26T06:00:00Z</StartDate><EndDate>2017-11-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-27T06:00:00Z</StartDate><EndDate>2017-11-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-28T06:00:00Z</StartDate><EndDate>2017-11-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-29T06:00:00Z</StartDate><EndDate>2017-11-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-11-30T06:00:00Z</StartDate><EndDate>2017-11-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-01T06:00:00Z</StartDate><EndDate>2017-12-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-02T06:00:00Z</StartDate><EndDate>2017-12-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-03T06:00:00Z</StartDate><EndDate>2017-12-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-04T06:00:00Z</StartDate><EndDate>2017-12-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-05T06:00:00Z</StartDate><EndDate>2017-12-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-06T06:00:00Z</StartDate><EndDate>2017-12-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-07T06:00:00Z</StartDate><EndDate>2017-12-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-08T06:00:00Z</StartDate><EndDate>2017-12-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-09T06:00:00Z</StartDate><EndDate>2017-12-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-10T06:00:00Z</StartDate><EndDate>2017-12-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-11T06:00:00Z</StartDate><EndDate>2017-12-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-12T06:00:00Z</StartDate><EndDate>2017-12-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-13T06:00:00Z</StartDate><EndDate>2017-12-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-14T06:00:00Z</StartDate><EndDate>2017-12-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-15T06:00:00Z</StartDate><EndDate>2017-12-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-16T06:00:00Z</StartDate><EndDate>2017-12-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-17T06:00:00Z</StartDate><EndDate>2017-12-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-18T06:00:00Z</StartDate><EndDate>2017-12-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-19T06:00:00Z</StartDate><EndDate>2017-12-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-20T06:00:00Z</StartDate><EndDate>2017-12-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-21T06:00:00Z</StartDate><EndDate>2017-12-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-22T06:00:00Z</StartDate><EndDate>2017-12-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-23T06:00:00Z</StartDate><EndDate>2017-12-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-24T06:00:00Z</StartDate><EndDate>2017-12-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-25T06:00:00Z</StartDate><EndDate>2017-12-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-26T06:00:00Z</StartDate><EndDate>2017-12-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-27T06:00:00Z</StartDate><EndDate>2017-12-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-28T06:00:00Z</StartDate><EndDate>2017-12-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-29T06:00:00Z</StartDate><EndDate>2017-12-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-30T06:00:00Z</StartDate><EndDate>2017-12-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2017-12-31T06:00:00Z</StartDate><EndDate>2017-12-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-01T06:00:00Z</StartDate><EndDate>2018-01-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-02T06:00:00Z</StartDate><EndDate>2018-01-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-03T06:00:00Z</StartDate><EndDate>2018-01-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-04T06:00:00Z</StartDate><EndDate>2018-01-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-05T06:00:00Z</StartDate><EndDate>2018-01-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-06T06:00:00Z</StartDate><EndDate>2018-01-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-07T06:00:00Z</StartDate><EndDate>2018-01-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-08T06:00:00Z</StartDate><EndDate>2018-01-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-09T06:00:00Z</StartDate><EndDate>2018-01-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-10T06:00:00Z</StartDate><EndDate>2018-01-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-11T06:00:00Z</StartDate><EndDate>2018-01-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-12T06:00:00Z</StartDate><EndDate>2018-01-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-13T06:00:00Z</StartDate><EndDate>2018-01-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-14T06:00:00Z</StartDate><EndDate>2018-01-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-15T06:00:00Z</StartDate><EndDate>2018-01-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-16T06:00:00Z</StartDate><EndDate>2018-01-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-17T06:00:00Z</StartDate><EndDate>2018-01-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-18T06:00:00Z</StartDate><EndDate>2018-01-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-19T06:00:00Z</StartDate><EndDate>2018-01-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-20T06:00:00Z</StartDate><EndDate>2018-01-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-21T06:00:00Z</StartDate><EndDate>2018-01-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-22T06:00:00Z</StartDate><EndDate>2018-01-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-23T06:00:00Z</StartDate><EndDate>2018-01-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-24T06:00:00Z</StartDate><EndDate>2018-01-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-25T06:00:00Z</StartDate><EndDate>2018-01-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-26T06:00:00Z</StartDate><EndDate>2018-01-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-27T06:00:00Z</StartDate><EndDate>2018-01-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-28T06:00:00Z</StartDate><EndDate>2018-01-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-29T06:00:00Z</StartDate><EndDate>2018-01-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-30T06:00:00Z</StartDate><EndDate>2018-01-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-01-31T06:00:00Z</StartDate><EndDate>2018-01-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-01T06:00:00Z</StartDate><EndDate>2018-02-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-02T06:00:00Z</StartDate><EndDate>2018-02-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-03T06:00:00Z</StartDate><EndDate>2018-02-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-04T06:00:00Z</StartDate><EndDate>2018-02-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-05T06:00:00Z</StartDate><EndDate>2018-02-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-06T06:00:00Z</StartDate><EndDate>2018-02-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-07T06:00:00Z</StartDate><EndDate>2018-02-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-08T06:00:00Z</StartDate><EndDate>2018-02-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-09T06:00:00Z</StartDate><EndDate>2018-02-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-10T06:00:00Z</StartDate><EndDate>2018-02-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-11T06:00:00Z</StartDate><EndDate>2018-02-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-12T06:00:00Z</StartDate><EndDate>2018-02-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-13T06:00:00Z</StartDate><EndDate>2018-02-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-14T06:00:00Z</StartDate><EndDate>2018-02-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-15T06:00:00Z</StartDate><EndDate>2018-02-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-16T06:00:00Z</StartDate><EndDate>2018-02-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-17T06:00:00Z</StartDate><EndDate>2018-02-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-18T06:00:00Z</StartDate><EndDate>2018-02-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-19T06:00:00Z</StartDate><EndDate>2018-02-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-20T06:00:00Z</StartDate><EndDate>2018-02-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-21T06:00:00Z</StartDate><EndDate>2018-02-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-22T06:00:00Z</StartDate><EndDate>2018-02-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-23T06:00:00Z</StartDate><EndDate>2018-02-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-24T06:00:00Z</StartDate><EndDate>2018-02-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-25T06:00:00Z</StartDate><EndDate>2018-02-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-26T06:00:00Z</StartDate><EndDate>2018-02-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-27T06:00:00Z</StartDate><EndDate>2018-02-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-02-28T06:00:00Z</StartDate><EndDate>2018-02-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-01T06:00:00Z</StartDate><EndDate>2018-03-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-02T06:00:00Z</StartDate><EndDate>2018-03-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-03T06:00:00Z</StartDate><EndDate>2018-03-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-04T06:00:00Z</StartDate><EndDate>2018-03-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-05T06:00:00Z</StartDate><EndDate>2018-03-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-06T06:00:00Z</StartDate><EndDate>2018-03-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-07T06:00:00Z</StartDate><EndDate>2018-03-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-08T06:00:00Z</StartDate><EndDate>2018-03-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-09T06:00:00Z</StartDate><EndDate>2018-03-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-10T06:00:00Z</StartDate><EndDate>2018-03-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-11T06:00:00Z</StartDate><EndDate>2018-03-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-12T06:00:00Z</StartDate><EndDate>2018-03-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-13T06:00:00Z</StartDate><EndDate>2018-03-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-14T06:00:00Z</StartDate><EndDate>2018-03-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-15T06:00:00Z</StartDate><EndDate>2018-03-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-16T06:00:00Z</StartDate><EndDate>2018-03-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-17T06:00:00Z</StartDate><EndDate>2018-03-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-18T06:00:00Z</StartDate><EndDate>2018-03-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-19T06:00:00Z</StartDate><EndDate>2018-03-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-20T06:00:00Z</StartDate><EndDate>2018-03-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-21T06:00:00Z</StartDate><EndDate>2018-03-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-22T06:00:00Z</StartDate><EndDate>2018-03-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-23T06:00:00Z</StartDate><EndDate>2018-03-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-24T06:00:00Z</StartDate><EndDate>2018-03-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-25T06:00:00Z</StartDate><EndDate>2018-03-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-26T06:00:00Z</StartDate><EndDate>2018-03-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-27T06:00:00Z</StartDate><EndDate>2018-03-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-28T06:00:00Z</StartDate><EndDate>2018-03-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-29T06:00:00Z</StartDate><EndDate>2018-03-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-30T06:00:00Z</StartDate><EndDate>2018-03-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-03-31T06:00:00Z</StartDate><EndDate>2018-03-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-01T06:00:00Z</StartDate><EndDate>2018-04-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-02T06:00:00Z</StartDate><EndDate>2018-04-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-03T06:00:00Z</StartDate><EndDate>2018-04-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-04T06:00:00Z</StartDate><EndDate>2018-04-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-05T06:00:00Z</StartDate><EndDate>2018-04-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-06T06:00:00Z</StartDate><EndDate>2018-04-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-07T06:00:00Z</StartDate><EndDate>2018-04-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-08T06:00:00Z</StartDate><EndDate>2018-04-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-09T06:00:00Z</StartDate><EndDate>2018-04-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-10T06:00:00Z</StartDate><EndDate>2018-04-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-11T06:00:00Z</StartDate><EndDate>2018-04-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-12T06:00:00Z</StartDate><EndDate>2018-04-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-13T06:00:00Z</StartDate><EndDate>2018-04-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-14T06:00:00Z</StartDate><EndDate>2018-04-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-15T06:00:00Z</StartDate><EndDate>2018-04-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-16T06:00:00Z</StartDate><EndDate>2018-04-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-17T06:00:00Z</StartDate><EndDate>2018-04-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-18T06:00:00Z</StartDate><EndDate>2018-04-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-19T06:00:00Z</StartDate><EndDate>2018-04-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-20T06:00:00Z</StartDate><EndDate>2018-04-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-21T06:00:00Z</StartDate><EndDate>2018-04-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-22T06:00:00Z</StartDate><EndDate>2018-04-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-23T06:00:00Z</StartDate><EndDate>2018-04-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-24T06:00:00Z</StartDate><EndDate>2018-04-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-25T06:00:00Z</StartDate><EndDate>2018-04-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-26T06:00:00Z</StartDate><EndDate>2018-04-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-27T06:00:00Z</StartDate><EndDate>2018-04-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-28T06:00:00Z</StartDate><EndDate>2018-04-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-29T06:00:00Z</StartDate><EndDate>2018-04-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-04-30T06:00:00Z</StartDate><EndDate>2018-04-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-01T06:00:00Z</StartDate><EndDate>2018-05-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-02T06:00:00Z</StartDate><EndDate>2018-05-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-03T06:00:00Z</StartDate><EndDate>2018-05-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-04T06:00:00Z</StartDate><EndDate>2018-05-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-05T06:00:00Z</StartDate><EndDate>2018-05-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-06T06:00:00Z</StartDate><EndDate>2018-05-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-07T06:00:00Z</StartDate><EndDate>2018-05-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-08T06:00:00Z</StartDate><EndDate>2018-05-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-09T06:00:00Z</StartDate><EndDate>2018-05-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-10T06:00:00Z</StartDate><EndDate>2018-05-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-11T06:00:00Z</StartDate><EndDate>2018-05-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-12T06:00:00Z</StartDate><EndDate>2018-05-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-13T06:00:00Z</StartDate><EndDate>2018-05-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-14T06:00:00Z</StartDate><EndDate>2018-05-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-15T06:00:00Z</StartDate><EndDate>2018-05-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-16T06:00:00Z</StartDate><EndDate>2018-05-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-17T06:00:00Z</StartDate><EndDate>2018-05-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-18T06:00:00Z</StartDate><EndDate>2018-05-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-19T06:00:00Z</StartDate><EndDate>2018-05-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-20T06:00:00Z</StartDate><EndDate>2018-05-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-21T06:00:00Z</StartDate><EndDate>2018-05-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-22T06:00:00Z</StartDate><EndDate>2018-05-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-23T06:00:00Z</StartDate><EndDate>2018-05-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-24T06:00:00Z</StartDate><EndDate>2018-05-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-25T06:00:00Z</StartDate><EndDate>2018-05-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-26T06:00:00Z</StartDate><EndDate>2018-05-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-27T06:00:00Z</StartDate><EndDate>2018-05-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-28T06:00:00Z</StartDate><EndDate>2018-05-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-29T06:00:00Z</StartDate><EndDate>2018-05-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-30T06:00:00Z</StartDate><EndDate>2018-05-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-05-31T06:00:00Z</StartDate><EndDate>2018-05-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-01T06:00:00Z</StartDate><EndDate>2018-06-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-02T06:00:00Z</StartDate><EndDate>2018-06-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-03T06:00:00Z</StartDate><EndDate>2018-06-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-04T06:00:00Z</StartDate><EndDate>2018-06-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-05T06:00:00Z</StartDate><EndDate>2018-06-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-06T06:00:00Z</StartDate><EndDate>2018-06-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-07T06:00:00Z</StartDate><EndDate>2018-06-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-08T06:00:00Z</StartDate><EndDate>2018-06-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-09T06:00:00Z</StartDate><EndDate>2018-06-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-10T06:00:00Z</StartDate><EndDate>2018-06-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-11T06:00:00Z</StartDate><EndDate>2018-06-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-12T06:00:00Z</StartDate><EndDate>2018-06-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-13T06:00:00Z</StartDate><EndDate>2018-06-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-14T06:00:00Z</StartDate><EndDate>2018-06-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-15T06:00:00Z</StartDate><EndDate>2018-06-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-16T06:00:00Z</StartDate><EndDate>2018-06-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-17T06:00:00Z</StartDate><EndDate>2018-06-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-18T06:00:00Z</StartDate><EndDate>2018-06-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-19T06:00:00Z</StartDate><EndDate>2018-06-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-20T06:00:00Z</StartDate><EndDate>2018-06-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-21T06:00:00Z</StartDate><EndDate>2018-06-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-22T06:00:00Z</StartDate><EndDate>2018-06-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-23T06:00:00Z</StartDate><EndDate>2018-06-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-24T06:00:00Z</StartDate><EndDate>2018-06-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-25T06:00:00Z</StartDate><EndDate>2018-06-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-26T06:00:00Z</StartDate><EndDate>2018-06-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-27T06:00:00Z</StartDate><EndDate>2018-06-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-28T06:00:00Z</StartDate><EndDate>2018-06-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-29T06:00:00Z</StartDate><EndDate>2018-06-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-06-30T06:00:00Z</StartDate><EndDate>2018-06-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-01T06:00:00Z</StartDate><EndDate>2018-07-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-02T06:00:00Z</StartDate><EndDate>2018-07-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-03T06:00:00Z</StartDate><EndDate>2018-07-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-04T06:00:00Z</StartDate><EndDate>2018-07-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-05T06:00:00Z</StartDate><EndDate>2018-07-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-06T06:00:00Z</StartDate><EndDate>2018-07-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-07T06:00:00Z</StartDate><EndDate>2018-07-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-08T06:00:00Z</StartDate><EndDate>2018-07-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-09T06:00:00Z</StartDate><EndDate>2018-07-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-10T06:00:00Z</StartDate><EndDate>2018-07-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-11T06:00:00Z</StartDate><EndDate>2018-07-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-12T06:00:00Z</StartDate><EndDate>2018-07-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-13T06:00:00Z</StartDate><EndDate>2018-07-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-14T06:00:00Z</StartDate><EndDate>2018-07-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-15T06:00:00Z</StartDate><EndDate>2018-07-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-16T06:00:00Z</StartDate><EndDate>2018-07-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-17T06:00:00Z</StartDate><EndDate>2018-07-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-18T06:00:00Z</StartDate><EndDate>2018-07-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-19T06:00:00Z</StartDate><EndDate>2018-07-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-20T06:00:00Z</StartDate><EndDate>2018-07-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-21T06:00:00Z</StartDate><EndDate>2018-07-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-22T06:00:00Z</StartDate><EndDate>2018-07-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-23T06:00:00Z</StartDate><EndDate>2018-07-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-24T06:00:00Z</StartDate><EndDate>2018-07-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-25T06:00:00Z</StartDate><EndDate>2018-07-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-26T06:00:00Z</StartDate><EndDate>2018-07-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-27T06:00:00Z</StartDate><EndDate>2018-07-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-28T06:00:00Z</StartDate><EndDate>2018-07-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-29T06:00:00Z</StartDate><EndDate>2018-07-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-30T06:00:00Z</StartDate><EndDate>2018-07-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-07-31T06:00:00Z</StartDate><EndDate>2018-07-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-01T06:00:00Z</StartDate><EndDate>2018-08-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-02T06:00:00Z</StartDate><EndDate>2018-08-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-03T06:00:00Z</StartDate><EndDate>2018-08-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-04T06:00:00Z</StartDate><EndDate>2018-08-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-05T06:00:00Z</StartDate><EndDate>2018-08-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-06T06:00:00Z</StartDate><EndDate>2018-08-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-07T06:00:00Z</StartDate><EndDate>2018-08-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-08T06:00:00Z</StartDate><EndDate>2018-08-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-09T06:00:00Z</StartDate><EndDate>2018-08-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-10T06:00:00Z</StartDate><EndDate>2018-08-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-11T06:00:00Z</StartDate><EndDate>2018-08-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-12T06:00:00Z</StartDate><EndDate>2018-08-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-13T06:00:00Z</StartDate><EndDate>2018-08-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-14T06:00:00Z</StartDate><EndDate>2018-08-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-15T06:00:00Z</StartDate><EndDate>2018-08-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-16T06:00:00Z</StartDate><EndDate>2018-08-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-17T06:00:00Z</StartDate><EndDate>2018-08-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-18T06:00:00Z</StartDate><EndDate>2018-08-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-19T06:00:00Z</StartDate><EndDate>2018-08-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-20T06:00:00Z</StartDate><EndDate>2018-08-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-21T06:00:00Z</StartDate><EndDate>2018-08-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-22T06:00:00Z</StartDate><EndDate>2018-08-22T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-23T06:00:00Z</StartDate><EndDate>2018-08-23T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-24T06:00:00Z</StartDate><EndDate>2018-08-24T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-25T06:00:00Z</StartDate><EndDate>2018-08-25T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-26T06:00:00Z</StartDate><EndDate>2018-08-26T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-27T06:00:00Z</StartDate><EndDate>2018-08-27T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-28T06:00:00Z</StartDate><EndDate>2018-08-28T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-29T06:00:00Z</StartDate><EndDate>2018-08-29T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-30T06:00:00Z</StartDate><EndDate>2018-08-30T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-08-31T06:00:00Z</StartDate><EndDate>2018-08-31T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-01T06:00:00Z</StartDate><EndDate>2018-09-01T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-02T06:00:00Z</StartDate><EndDate>2018-09-02T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-03T06:00:00Z</StartDate><EndDate>2018-09-03T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-04T06:00:00Z</StartDate><EndDate>2018-09-04T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-05T06:00:00Z</StartDate><EndDate>2018-09-05T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-06T06:00:00Z</StartDate><EndDate>2018-09-06T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-07T06:00:00Z</StartDate><EndDate>2018-09-07T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-08T06:00:00Z</StartDate><EndDate>2018-09-08T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-09T06:00:00Z</StartDate><EndDate>2018-09-09T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-10T06:00:00Z</StartDate><EndDate>2018-09-10T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-11T06:00:00Z</StartDate><EndDate>2018-09-11T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-12T06:00:00Z</StartDate><EndDate>2018-09-12T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-13T06:00:00Z</StartDate><EndDate>2018-09-13T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-14T06:00:00Z</StartDate><EndDate>2018-09-14T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-15T06:00:00Z</StartDate><EndDate>2018-09-15T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-16T06:00:00Z</StartDate><EndDate>2018-09-16T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-17T06:00:00Z</StartDate><EndDate>2018-09-17T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-18T06:00:00Z</StartDate><EndDate>2018-09-18T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-19T06:00:00Z</StartDate><EndDate>2018-09-19T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-20T06:00:00Z</StartDate><EndDate>2018-09-20T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-21T06:00:00Z</StartDate><EndDate>2018-09-21T07:00:00Z</EndDate></RecurringEventDates><RecurringEventDates><StartDate>2018-09-22T06:00:00Z</StartDate><EndDate>2018-09-22T07:00:00Z</EndDate></RecurringEventDates></ArrayOfRecurringEventDates>'
	,@IsCopyEvent = 1
	,@EventTitle = 'manoj individual check 12'
	,@StartDate = '2017-09-03T08:00:00'
	,@EndDate = '2017-09-03T09:00:00'
	,@EventTimeZone = 'Hawaiian Standard Time'
	,@AllDayFlag = 0
	,@RecurrenceRule = 'FREQ=DAILY;UNTIL=undefinedInvalid dateundefinedT235959Z'
	,@RecurrenceID = 0
	,@RecurrenceException = ''
	,@Description = 'Test'
	,@Remarks = ''
	,@LocationId = null
	,@Location = ''
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@UserTimeZone = 345
	,@CheckAttendance = false
	,@Opponent = ''
	,@IsPublicEvent = 0
	,@IsSignUpRequired = 1
	,@SignUpDueDate = null
	,@IsPublished = 0
	,@PublishedDate = '7/19/2017 4:45:50 AM'
	,@FeeAmount = 0
	,@MaxMemberAllowed = 100
	,@ReminderTime = '0'
	,@IsOrganizationEvent = 1
	,@WaitingListAllowed = 1
	,@VisibilityFlag = 1
	,@InviteeXML = '<INVITEES><INVITE TYPE="G">12</INVITE><INVITE TYPE="P">1907</INVITE><INVITE TYPE="C">1141</INVITE><INVITE TYPE="C">1166</INVITE><INVITE TYPE="C">1164</INVITE><INVITE TYPE="C">1167</INVITE><INVITE TYPE="C">1165</INVITE><INVITE TYPE="T">1284</INVITE><INVITE TYPE="P">1908</INVITE><INVITE TYPE="C">1147</INVITE></INVITEES>'
	,@EventCoachesXML = '<EVENTCOACHES></EVENTCOACHES>'
	,@SeasonTeamId = 0
	,@ProgramTypeCode = 'BENCHMARK'
	,@EmailInviteesXML = ''
	,@ProgramTemplateId = ''
	,@DiscountIds = ''
	,@EventDocumentName	= ''
	,@SingleFeeForGroupEvent = 0
	,@RecurrenceEndDate = '2018-09-22T07:00:00Z'
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
*/
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.RecurrenceEvent.Save]
	@ActionType = 'UPDATE'
	,@EventMetaId = 3089
	,@OwnerOrganizationId  = 2
	,@RequestingUserId  = 3
	,@SeasonId = 51
	,@EventTypeId  = 12
	,@EventDates = ''
	,@IsCopyEvent = 0
	,@EventTitle = '3rd one'
	,@StartDate = '7/18/2017 9:15:00 PM'
	,@EndDate = '7/19/2017 10:15:00 PM'
	,@EventTimeZone = 'Central Standard Time'
	,@AllDayFlag = 0
	,@RecurrenceRule = ''
	,@RecurrenceID = 0
	,@RecurrenceException = ''
	,@Description = 'Test'
	,@Remarks = ''
	,@LocationId = 6
	,@Location = ''
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@CheckAttendance = false
	,OpponentTeamId = null
	,@Opponent = ''
	,@IsPublicEvent = 0
	,@IsSignUpRequired = 1
	,@SignUpDueDate = '7/19/2017 12:00:00 AM'
	,@IsPublished = 0
	,@PublishedDate = '7/19/2017 4:45:50 AM'
	,@FeeAmount = 0
	,@MaxMemberAllowed = 100
	,@ReminderTime = '0'
	,@IsOrganizationEvent = 1
	,@WaitingListAllowed = 1
	,@VisibilityFlag = 1
	,@InviteeXML = '<INVITEES></INVITEES>'
	,@EventCoachesXML = '<EVENTCOACHES></EVENTCOACHES>'
	,@SeasonTeamId = 0
	,@ProgramTypeCode = 'BENCHMARK'
	,@EmailInviteesXML = ''
	,@AgeGroupId = 0
	,@ProgramTemplateId = ''
	,@DiscountIds = ''
	,@EventDocumentName	= ''
	,@SingleFeeForGroupEvent = 0
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
-- 
*/
ALTER PROCEDURE [dbo].[sp.RecurrenceEvent.Save] 
(
  @ActionType                           VARCHAR(10)
  ,@EventMetaId                         INT = 0
  ,@OwnerOrganizationId                 INT = NULL
  ,@SeasonId                            INT = 0
  ,@EventTypeId                         INT = NULL
  ,@EventTitle                          VARCHAR(100) = NULL
  ,@StartDate                           DATETIME = NULL
  ,@EndDate                             DATETIME = NULL
  ,@EventDates                          XML = NULL
  ,@EventTimeZone                       VARCHAR(100) = NULL
  ,@AllDayFlag                          BIT = NULL
  ,@RecurrenceRule                      VARCHAR(1000) = NULL
  ,@RecurrenceID                        INT = NULL
  ,@RecurrenceException                 VARCHAR(MAX) = NULL
  ,@Description                         VARCHAR(MAX) = NULL
  ,@Remarks                             VARCHAR(MAX) = NULL -- use as Event Notes
  ,@LocationId                          BIGINT = NULL --added to track LocationId
  ,@Location                            VARCHAR(600) = NULL
  ,@IsTeamEvent                         BIT = NULL
  ,@EventStatusId                       INT = NULL
  ,@CheckAttendance                     BIT = NULL
  ,@IsActive                            BIT = NULL
  ,@UserId								INT
  ,@RequestingUserId                    INT
  ,@IsPublicEvent                       BIT = NULL
  ,@IsFeeRequired                       BIT = NULL
  ,@IsSignUpRequired                    BIT = NULL
  ,@SignUpDueDate                       DATETIME = NULL
  ,@IsPublished                         BIT = NULL
  ,@PublishedDate                       DATETIME = NULL
  ,@FeeAmount                           MONEY = NULL
  ,@MaxMemberAllowed                    INT = NULL
  ,@ReminderTime                        VARCHAR(50) = NULL
  ,@IsOrganizationEvent                 BIT = NULL
  ,@WaitingListAllowed                  BIT = NULL
  ,@VisibilityFlag                      BIT = NULL
  ,@ReminderFlag                        BIT = NULL
  ,@InviteeXML                          XML
  ,@EventCoachesXML                     XML
  ,@EmailInviteesXML                    XML
  ,@ProgramTypeCode                     VARCHAR(20) = NULL
  ,@AgeGroupId                          INT = NULL
  ,@ProgramTemplateId                   INT = NULL
  ,@SeasonTeamId                        INT = 0
  ,@OpponentTeamId                            INT = NULL
  ,@Opponent                            VARCHAR(100) = NULL
  ,@IsCopyEvent                         BIT = NULL
  ,@IsPrivate                           BIT = NULL
  ,@ImportanceLevel                     CHAR(1) = NULL
  ,@UnSubscribeFlag                     BIT = 0
  ,@HasSurvey                           BIT = 0
  ,@SurveyId                            INT = 0
  ,@TournamentUrl                       VARCHAR(500) = NULL
  ,@OfferedSeasonId                     INT = 0 -- added on 11-May-2016 (for Tryout only)
  ,@OfferedSeasonTeamId                 INT = 0
  ,@IsExceptionUpdateOnly               BIT = 0
  ,@UserTimezone                        VARCHAR(100) = NULL
  ,@PlayerCanExecute                    BIT = 0
  ,@CreditCardFeesByInvitee             BIT = 0
  ,@TransactionFeesByInvitee            BIT = 0
  ,@DiscountIds                         VARCHAR(200) = ''
  ,@ParentEventId                       BIGINT = 0
  ,@EventImage                          VARCHAR(512) = ''
  ,@AddNewInviteesInAllIndividualEvents BIT = 0
  ,@EventImageRemove                    BIT = 0
  ,@EventDocument                       VARCHAR(512) = ''
  ,@EventDocumentRemove                 BIT = 0
  ,@DeleteAllIndividualEvents           BIT = 0
  ,@UpdateSeriesIndividual              BIT = 0
  ,@EventDocumentName                   VARCHAR(500) = ''
  ,@SingleFeeForGroupEvent              BIT = 0
  ,@ReservationId                       BIGINT = NULL
  ,@RecurrenceEndDate					DATETIME = NULL
  ,@ReturnPrimaryID                     VARCHAR(25) = NULL OUTPUT
  ,@ReturnGUID                          VARCHAR(50) = NULL OUTPUT
  ,@MsgType                             VARCHAR(10) = NULL OUTPUT
  ,@MsgText                             VARCHAR(100) = NULL OUTPUT)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @PrimaryEventId   BIGINT,           @PrimaryEventGUID VARCHAR(50), @cnt INT = 1;
	DECLARE @SeasonStartDate DATE, @SeasonEndDate DATE

    IF @SurveyId = 0
        SET @SurveyId = NULL;
	IF @ReservationId = 0
		SET @ReservationId = NULL;
	
	IF  ISNULL(@ReservationId,0) <> 0
	BEGIN
		IF ISNULL(@LocationId,0) = 0
		BEGIN
			SET @ReturnPrimaryID  = ''
			SET @ReturnGUID  = ''
			SET @MsgType  = 'ERROR'
			SET @MsgText  = 'Location not selected'
			RETURN;
		END;
		ELSE		
		BEGIN
			IF NOT EXISTS (SELECT 1
						FROM 
							Reservation R WITH (NOLOCK)
						INNER JOIN
							Station S WITH (NOLOCK)
							ON S.StationId = R.StationId
						INNER JOIN
							Location L WITH (NOLOCK)
							ON L.LocationId = S.LocationId
						WHERE
							R.ReservationId = @ReservationId
							AND L.LocationId = @LocationId)
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Please choose the valid loaction for the resevation.'
				RETURN;
			END;
		END;
	END;
	
	-- IF RequestingUserId is coach 
	IF EXISTS (SELECT 1 FROM OrganizationCoach WHERE UserId = @RequestingUserId AND DeletedDate IS NULL)
	BEGIN
		SELECT @SeasonStartDate = SeasonStartDate, @SeasonEndDate = SeasonEndDate 
		FROM	
			OrgSeason OS
		WHERE	
			OS.SeasonId = @SeasonId
			AND OS.DeletedDate IS NULL;
			
		IF @RecurrenceEndDate IS NOT NULL
		BEGIN
			IF @RecurrenceEndDate > @SeasonEndDate
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
				RETURN;
			END;
		END;
		ELSE
		BEGIN
			IF @EndDate > @SeasonEndDate
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
				RETURN;
			END;
		END;
		
		IF @StartDate < @SeasonStartDate
		BEGIN
			SET @ReturnPrimaryID  = ''
			SET @ReturnGUID  = ''
			SET @MsgType  = 'ERROR'
			SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
			RETURN;
		END;
	
	END;
	
	
    IF @IsCopyEvent = 1    AND ISNULL(@RecurrenceRule, '') <> ''
	BEGIN
		
		BEGIN TRANSACTION Individual_Event

		SELECT @EventImage = EventImage
		FROM   [dbo].[EventMeta] WITH (NOLOCK)
		WHERE  EventMetaId = @EventMetaId;

		SET  @RecurrenceEndDate = NULL
		
		SELECT T.C.value('StartDate[1]', 'DATETIME') AS StartDate,
			   T.C.value('EndDate[1]', 'DATETIME')   AS EndDate
		INTO   #Tmp_EventDates
		FROM   @EventDates.nodes('/ArrayOfRecurringEventDates/RecurringEventDates') T(C)
		--WHERE  T.C.value('StartDate[1]', 'DATETIME') <= DATEADD(DD,1, @RecurrenceEndDate);
		
		--SELECT 'MA1', * FROM #Tmp_EventDates
		DECLARE @TmpDates AS UT_EventDate;
		
		
		--SELECT 'MA2',* FROM @TmpDates
		IF @ActionType = 'ADD'
		BEGIN
		 print 'barahi1'
		 
			INSERT INTO @TmpDates 
			SELECT * FROM #Tmp_EventDates --where startdate  <= DATEADD(DD,1, @RecurrenceEndDate);
		
			EXEC [dbo].[sp.EventMeta.IndividualInsert]
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@EventDates = @TmpDates,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@ParentEventId = @ParentEventId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DiscountIds = @DiscountIds,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
			
			--SET @ReturnPrimaryID = @ReturnPrimaryID
			--SET @ReturnGUID = @ReturnGUID
			
			IF ISNULL(@MsgType, '') = 'ERROR'
			BEGIN
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;

				RETURN;
			END;
			
			COMMIT TRANSACTION Individual_Event;
		END;
		ELSE IF  @ActionType = 'UPDATE'
		BEGIN
			-- ALREADY A PART OF INDIVIDUAL SERIES
			IF EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId AND ParentEventId IS NOT NULL)
			OR EXISTS (SELECT 1 FROM EventMeta WHERE ParentEventId = @EventMetaId AND DeletedDate IS NULL)
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'This event is already part of individual Series';
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;
				RETURN;
			END;
			
			-- update the current Event
			EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
			@ActionType = 'UPDATE',
			@EventMetaId = @EventMetaId,
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@StartDate = @StartDate,
			@EndDate = @EndDate,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@RecurrenceRule = NULL,
			@RecurrenceID = @RecurrenceID,
			@RecurrenceException = @RecurrenceException,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
			@DiscountIds = @DiscountIds,
			@ParentEventId = NULL,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@UpdateSeriesIndividual = @UpdateSeriesIndividual,
			@EventDocumentName = @EventDocumentName,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
				
			-- FOR REST OF THE SERIES INDIVIDUAL
			SET @ParentEventId = @EventMetaId;
			
			-- DATE SERIES
			INSERT INTO @TmpDates 
			SELECT * FROM #Tmp_EventDates where startdate  <> @StartDate;
			
			EXEC [dbo].[sp.EventMeta.IndividualInsert]
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@EventDates = @TmpDates,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@ParentEventId = @ParentEventId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DiscountIds = @DiscountIds,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
			
			--SET @ReturnPrimaryID = @ReturnPrimaryID
			--SET @ReturnGUID = @ReturnGUID
			
			
			IF @MsgType = 'ERROR' --OR @MsgType IS NULL
			BEGIN
				--INSERT INTO ERRORLOG (errorManual) values ('recurrenceEvent after ERROR NULL');
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;

				RETURN;
			END;
			
			COMMIT TRANSACTION Individual_Event;
		
		END;
		/*BEGIN
			-- get start date and end date for individual event
			DECLARE @v_StartDate DATETIME,
					@v_EndDate   DATETIME				

			-- cursor declaration
			DECLARE DateCursor CURSOR FOR
			  SELECT StartDate,
					 EndDate
			  FROM   #Tmp_EventDates;

			-- cursor open
			OPEN DateCursor;

			FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate

			-- while loop to create individual event
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF @ActionType = 'UPDATE'
					AND ISNULL(@EventMetaId, 0) <> 0
					AND @StartDate = @v_StartDate
					AND @EndDate = @v_Enddate
				BEGIN
					EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
					  @ActionType = @ActionType,
					  @EventMetaId = @EventMetaId,
					  @SeasonId = @SeasonId,
					  @OwnerOrganizationId = @OwnerOrganizationId,
					  @EventTypeId = @EventTypeId,
					  @EventTitle = @EventTitle,
					  @StartDate = @StartDate,
					  @EndDate = @EndDate,
					  @EventTimeZone = @EventTimeZone,
					  @AllDayFlag = @AllDayFlag,
					  @RecurrenceRule = NULL,
					  @RecurrenceID = NULL,
					  @RecurrenceException = NULL,
					  @Description = @Description,
					  @Remarks = @Remarks,
					  @LocationId = @LocationId,
					  @Location = @Location,
					  @IsTeamEvent = @IsTeamEvent,
					  @EventStatusId = @EventStatusId,
					  @CheckAttendance = @CheckAttendance,
					  @IsActive = @IsActive,
					  @UserId = @UserId ,
					  @RequestingUserId = @RequestingUserId,
					  @IsPublicEvent = @IsPublicEvent,
					  @IsFeeRequired = @IsFeeRequired,
					  @IsSignUpRequired = @IsSignUpRequired,
					  @SignUpDueDate = @SignUpDueDate,
					  @IsPublished = @IsPublished,
					  @PublishedDate = @PublishedDate,
					  @FeeAmount = @FeeAmount,
					  @MaxMemberAllowed = @MaxMemberAllowed,
					  @ReminderTime = @ReminderTime,
					  @IsOrganizationEvent = @IsOrganizationEvent,
					  @WaitingListAllowed = @WaitingListAllowed,
					  @VisibilityFlag = @VisibilityFlag,
					  @ReminderFlag = @ReminderFlag,
					  @InviteeXML = @InviteeXML,
					  @EventCoachesXML = @EventCoachesXML,
					  @EmailInviteesXML = @EmailInviteesXML,
					  @ProgramTypeCode = @ProgramTypeCode,
					  @AgeGroupId = @AgeGroupId,
					  @ProgramTemplateId = @ProgramTemplateId,
					  @SeasonTeamId = @SeasonTeamId,
					  @Opponent = @Opponent,
					  @IsPrivate = @IsPrivate,
					  @ImportanceLevel = @ImportanceLevel,
					  @UnSubscribeFlag = @UnSubscribeFlag,
					  @HasSurvey = @HasSurvey,
					  @SurveyId = @SurveyId,
					  @TournamentUrl = @TournamentUrl,
					  @OfferedSeasonId = @OfferedSeasonId,
					  @OfferedSeasonTeamId = @OfferedSeasonTeamId,
					  @IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
					  @UserTimezone = @UserTimezone,
					  @PlayerCanExecute = @PlayerCanExecute,
					  @CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
					  @TransactionFeesByInvitee = @TransactionFeesByInvitee,
					  @EventImage = @EventImage,
					  @EventImageRemove = @EventImageRemove,
					  @EventDocument = @EventDocument,
					  @EventDocumentRemove = @EventDocumentRemove,
					  @DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
					  @ParentEventId = @ParentEventId,
					  @DiscountIds = @DiscountIds,
					  @AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
					  @UpdateSeriesIndividual = @UpdateSeriesIndividual,
					  @EventDocumentName = @EventDocumentName,
					  @SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
					  @RecurrenceEndDate = @RecurrenceEndDate,
					  @ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
					  @ReturnGUID = @ReturnGUID OUTPUT,
					  @MsgType = @MsgType OUTPUT,
					  @MsgText = @MsgText OUTPUT

					IF ISNULL(@ParentEventId, 0) = 0
					BEGIN
						SET @ParentEventId = @ReturnPrimaryID;
						SET @PrimaryEventGUID = @ReturnGUID;
					END;
				END;
				

				IF ISNULL(@MsgType, '') = 'ERROR'
				BEGIN
					ROLLBACK TRANSACTION Individual_Event;

					RETURN;
				END;
					
				SET @cnt = @cnt + 1;

				FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate
			END;

			CLOSE DateCursor;

			DEALLOCATE DateCursor;

			COMMIT TRANSACTION Individual_Event;

			SET @ReturnPrimaryID = @ParentEventId
			SET @ReturnGUID = @PrimaryEventGUID
		END;*/
    END;
    ELSE
	BEGIN
		
		
		EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
		  @ActionType = @ActionType,
		  @EventMetaId = @EventMetaId,
		  @OwnerOrganizationId = @OwnerOrganizationId,
		  @SeasonId = @SeasonId,
		  @EventTypeId = @EventTypeId,
		  @EventTitle = @EventTitle,
		  @StartDate = @StartDate,
		  @EndDate = @EndDate,
		  @EventTimeZone = @EventTimeZone,
		  @AllDayFlag = @AllDayFlag,
		  @RecurrenceRule = @RecurrenceRule,
		  @RecurrenceID = @RecurrenceID,
		  @RecurrenceException = @RecurrenceException,
		  @Description = @Description,
		  @Remarks = @Remarks,
		  @LocationId = @LocationId,
		  @Location = @Location,
		  @IsTeamEvent = @IsTeamEvent,
		  @EventStatusId = @EventStatusId,
		  @CheckAttendance = @CheckAttendance,
		  @IsActive = @IsActive,
		  @UserId = @UserId,
		  @RequestingUserId = @RequestingUserId,
		  @IsPublicEvent = @IsPublicEvent,
		  @IsFeeRequired = @IsFeeRequired,
		  @IsSignUpRequired = @IsSignUpRequired,
		  @SignUpDueDate = @SignUpDueDate,
		  @IsPublished = @IsPublished,
		  @PublishedDate = @PublishedDate,
		  @FeeAmount = @FeeAmount,
		  @MaxMemberAllowed = @MaxMemberAllowed,
		  @ReminderTime = @ReminderTime,
		  @IsOrganizationEvent = @IsOrganizationEvent,
		  @WaitingListAllowed = @WaitingListAllowed,
		  @VisibilityFlag = @VisibilityFlag,
		  @ReminderFlag = @ReminderFlag,
		  @InviteeXML = @InviteeXML,
		  @EventCoachesXML = @EventCoachesXML,
		  @EmailInviteesXML = @EmailInviteesXML,
		  @ProgramTypeCode = @ProgramTypeCode,
		  @AgeGroupId = @AgeGroupId,
		  @ProgramTemplateId = @ProgramTemplateId,
		  @SeasonTeamId = @SeasonTeamId,
		  @OpponentTeamId = @OpponentTeamId,
		  @Opponent = @Opponent,
		  @IsPrivate = @IsPrivate,
		  @ImportanceLevel = @ImportanceLevel,
		  @UnSubscribeFlag = @UnSubscribeFlag,
		  @HasSurvey = @HasSurvey,
		  @SurveyId = @SurveyId,
		  @TournamentUrl = @TournamentUrl,
		  @OfferedSeasonId = @OfferedSeasonId,
		  @OfferedSeasonTeamId = @OfferedSeasonTeamId,
		  @IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
		  @UserTimezone = @UserTimezone,
		  @PlayerCanExecute = @PlayerCanExecute,
		  @CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
		  @TransactionFeesByInvitee = @TransactionFeesByInvitee,
		  @EventImage = @EventImage,
		  @EventImageRemove = @EventImageRemove,
		  @EventDocument = @EventDocument,
		  @EventDocumentRemove = @EventDocumentRemove,
		  @DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
		  @DiscountIds = @DiscountIds,
		  @ParentEventId = @ParentEventId,
		  @AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
		  @UpdateSeriesIndividual = @UpdateSeriesIndividual,
		  @EventDocumentName = @EventDocumentName,
		  @SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
		  @ReservationId = @ReservationId,
		  @RecurrenceEndDate = @RecurrenceEndDate,
		  @ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
		  @ReturnGUID = @ReturnGUID OUTPUT,
		  @MsgType = @MsgType OUTPUT,
		  @MsgText = @MsgText OUTPUT
		  
		 
	END;
 END; 
