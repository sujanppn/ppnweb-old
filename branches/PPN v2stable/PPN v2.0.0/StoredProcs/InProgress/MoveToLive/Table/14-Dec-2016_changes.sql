--======= 

ALTER TABLE EventMeta ADD ParentEventId	BIGINT;

ALTER TABLE EventMeta add InviteesBulkUpdate BIT;

ALTER TABLE EventMeta DROP COLUMN InviteesBulkUpdate

ALTER TABLE EventMeta ADD EventDocument VARCHAR(500);