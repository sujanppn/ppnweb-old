

/*  THIS IS USED TO GET ActivityGroup List for Admin section
Created by:      Deepshikha Khadgi
Created Date:    1-May-2016
Desc:            To Get Data From [dbo].[ActivityGroupForApi]
Test: 
EXEC [dbo].[ActivityGroupForApi]


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


CREATE Procedure [dbo].[ActivityGroupForApi]
As
Begin

Select ag.*,st.SportsName,ptc.PBTemplateCategoryName From ActivityGroup ag
Left Join SportsType st on ag.SportsId = st.SportsId
Left Join PBTemplateCategory ptc on ag.PBTemplateCategoryId = ptc.PBTemplateCategoryId


End;


