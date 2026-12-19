using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.ProgramBuilder;
namespace PPN.Service.ProgramBuilder
{
    public interface IProgramBuilderService
    {
        ActivityBuilderDetail ActivityBuilderGetDetails(int pbActivityId, int requestingUserId, string rootUrl = "");
        ActivityBuilderDetail ProgramTemplateActivityGetDetails(int pbTemplateActivityId, int requestingUserId, string rootUrl = "");
        ActivityBuilderMediaModel ActivityBuilderMediaGet(int pbActivityId, int requestingUserId, string rootUrl = "");
        ActivityBuilderPagination ActivityBuilderSearch(ActivityBuilderSearchInputModel searchModel);
        ActivitySelectPagination GetKPMActivity(KPMActivityInputModel searchModel);
        ActivitySearchPbPagination ActivitySearchPb(ActivitySearchPbInputModel searchModel);
        ActivityLookupPagination ActivityLookupList(ActivityBuilderSearchInputModel searchModel);
        void ActivityBuilderUpdate(ref ActivityBuilderInputModel model);
        //List<ActivityBuilderModel> ActivityBuilderGetList(int pbActivityId, int requestingUserId, string rootUrl = "");
        void ActivityBuilderMediaUpdate(int requestingUserId, string xml, string actionType, ref string msgType, ref string msgText);
        ActivityBuilderMediaDetailModel ActivityBuilderMediaDetail(int id, int requestingUserId, ref string msgType, ref string msgText);
        void ActivityBuilderCheckPermission(int pbActivityId, int requestingUserId, ref bool readPermission, ref bool writePermission, ref bool deletePermission, ref bool isActivityUsed);
        ActivityReportForPlayerPagination ActivityReportGet(ref ActivityReportFilterParam_Player param);
        List<MySelectModel> GetActivityMeasurementTypesDll(int id, int requestingUserId);
        List<MySelectModel> GetActivityListByPBTemplateId(int id, int requestingUserId);
        //raj for activity details
        List<ActivityReportDetail> GetActivityDetailsByPBTemplateId(int id, int requestingUserId);
        //Program template
        void ProgramTemplateUpdate(ref ProgramTemplateUpdateModel model);
        ProgramTemplatePagination ProgramTemplateSearch(ProgramTemplateSearchInputModel searchModel);
        ProgramTemplateLookupPagination ProgramTemplateLookup(ProgramTemplateLookupInputModel searchModel);
        ProgramTemplateDetail ProgramTemplateGetDetails(int pBTemplateId, int requestingUserId, string rootUrl = "",int? userId=0);

        ProgramTemplateDetail ProgramTemplateGetDetailsForPlayer(Int64 eventMetaId, int requestingUserId, string rootUrl = "", int? userId = 0);

        void ProgramTemplateCheckPermission(int pbTemplateId, int requestingUserId, ref bool readPermission, ref bool writePermission, ref bool deletePermission, ref bool isTemplateUsed,int? userId=0);
        void CheckIsAdminOfEventOrg(int userId, int? eventMetaId, ref bool IsAdminOfEventOrg);
        void PlayerActivityMeasurementLog(ref PlayerActivityMeasurementLogInputModel model);
        void PlayerActivityMeasurementEvaluationUpdate(ref PlayerActivityMeasurementEvaluationInputModel model);

        void PlayerDailyActivityLogUpdate(ref PlayerDailyActivityLog_UpdateInput input);

        PlayerDailyActivityLogPaginationModel PlayerDailyActivityLogGet(PlayerDailyActivityLog_GetInput input);

        void PlayerActivityGroupNoteUpdate(ref PlayerActivityGroupNote_SpInputModel model);
        void PlayerActivityNoteUpdate(ref PlayerActivityNote_SpInputModel model);
        PlayerActivityNote GetPlayerActivityNote(PlayerActivityNote_SpGetInputModel model);

        void PbTemplateCoachSummaryUpdate(ref PbTemplateCoachSummary_SpInputModel model);
        PbTemplateCoachSummary GetPbTemplateCoachSummary(int tryoutId, int requestingUserId);

        List<PlayerActivityLogAllowedModel> PlayerActivityLogAllowedGet(int orgId, int userId=0);

        void CopyProgramToOrganization(ref CopyProgramToOrg_SpInputModel model);

    }
    public class ProgramBuilderService : IProgramBuilderService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public ProgramBuilderService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public ActivityBuilderDetail ActivityBuilderGetDetails(int pbActivityId, int requestingUserId, string rootUrl = "")
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ActivityBuilderDetail)).HasName("[sp.ActivityBuilder.GetDetails]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBActivityId", pbActivityId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ActivityBuilderDetail>().FirstOrDefault();
            return data;
        }

        public ActivityBuilderDetail ProgramTemplateActivityGetDetails(int pbTemplateActivityId, int requestingUserId, string rootUrl = "")
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ActivityBuilderDetail)).HasName("[sp.ProgramTemplateActivity.GetDetails]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBTemplateActivityId", pbTemplateActivityId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ActivityBuilderDetail>().FirstOrDefault();
            return data;
        }

        public ActivityBuilderMediaModel ActivityBuilderMediaGet(int pbActivityId, int requestingUserId, string rootUrl = "")
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ActivityBuilderMediaModel)).HasName("[sp.ActivityBuilderMedia.Get]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBActivityId", pbActivityId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ActivityBuilderMediaModel>().FirstOrDefault();
            return data;
        }
        
        public ActivityBuilderPagination ActivityBuilderSearch(ActivityBuilderSearchInputModel searchModel)
        {
            var sp = new StoredProc<ActivityBuilderSearchInputModel>(typeof(ActivityBuilderModel), typeof(Pagination)).HasName("[sp.ActivityBuilder.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ActivityBuilderPagination
            {
                ActivityBuilderModel = rl.ToList<ActivityBuilderModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public ActivitySelectPagination GetKPMActivity(KPMActivityInputModel searchModel)
        {
            var sp = new StoredProc<KPMActivityInputModel>(typeof(ActivitySelectModel), typeof(Pagination)).HasName("[sp.ActivityListForKPM.get]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ActivitySelectPagination
            {
                Activity = rl.ToList<ActivitySelectModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public ActivitySearchPbPagination ActivitySearchPb(ActivitySearchPbInputModel searchModel)
        {
            var sp = new StoredProc<ActivitySearchPbInputModel>(typeof(ActivitySearchPbModel), typeof(Pagination)).HasName("[sp.ActivitySearch]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var activity = new ActivitySearchPbPagination
            {
                Activity = rl.ToList<ActivitySearchPbModel>(),
                Pagination = paginationItm
            };
            return activity;
        }

        public ActivityLookupPagination ActivityLookupList(ActivityBuilderSearchInputModel searchModel)
        {
            var sp = new StoredProc<ActivityBuilderSearchInputModel>(typeof(ActivityLookup), typeof(Pagination)).HasName("[sp.ActivityBuilder.GetLookupList]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ActivityLookupPagination
            {
                Activities = rl.ToList<ActivityLookup>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public void ActivityBuilderUpdate(ref ActivityBuilderInputModel model)
        {
            var sp = new StoredProc<ActivityBuilderInputModel>().HasName("[sp.ActivityBuilder.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void ActivityBuilderMediaUpdate(int requestingUserId, string xml, string actionType, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@ActionType", actionType);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@ActivityFiles", xml);

            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.ActivityBuilderMedia.Update]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public ActivityBuilderMediaDetailModel ActivityBuilderMediaDetail(int id, int requestingUserId, ref string msgType, ref string msgText)
        {
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@PBActivityFileId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc<ActivityBuilderMediaDetailModel>(typeof(ActivityBuilderMediaDetailModel)).HasName("[sp.ActivityBuilderMedia.GetDetail]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            return rl.ToList<ActivityBuilderMediaDetailModel>().FirstOrDefault();

        }

        public void ActivityBuilderCheckPermission(int pbActivityId, int requestingUserId, ref bool readPermission, ref bool writePermission, ref bool deletePermission, ref bool isActivityUsed)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ProgramTemplateDetail)).HasName("[sp.ActivityBuilder.CheckPermission]");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@PBActivityId", pbActivityId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@ReadPermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@WritePermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@DeletePermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@IsActivityUsed", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            bool.TryParse(p[2].Value.ToString(), out readPermission);
            bool.TryParse(p[3].Value.ToString(), out writePermission);
            bool.TryParse(p[4].Value.ToString(), out deletePermission);
            bool.TryParse(p[5].Value.ToString(), out isActivityUsed);
        }

        public ActivityReportForPlayerPagination ActivityReportGet(ref ActivityReportFilterParam_Player param)
        {
            var sp = new StoredProc<ActivityReportFilterParam_Player>(typeof(ActivityReportForPlayer), typeof(Pagination)).HasName("[PB.PlayerActivityMeasurement.ReportForPlayer]");
            var rl = _ppnStoredProcs.ExecSp(sp, param);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ActivityReportForPlayerPagination
            {
                ActivityListReport = rl.ToList<ActivityReportForPlayer>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public List<MySelectModel> GetActivityMeasurementTypesDll(int id, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBActivityId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sp =
                new StoredProc<MySelectModel>(typeof(MySelectModel)).HasName("[sp.ActivityBuilder.GetMeasurementTypes]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MySelectModel>();
        }

        public List<MySelectModel> GetActivityListByPBTemplateId(int id, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBTemplateId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sp =
                new StoredProc<MySelectModel>(typeof(MySelectModel)).HasName("[sp.GetActivityListByPBTemplateId]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MySelectModel>();
        }

        public void ProgramTemplateUpdate(ref ProgramTemplateUpdateModel model)
        {
            var sp = new StoredProc<ProgramTemplateUpdateModel>().HasName("[sp.ProgramTemplate.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public ProgramTemplatePagination ProgramTemplateSearch(ProgramTemplateSearchInputModel searchModel)
        {
            var sp = new StoredProc<ProgramTemplateSearchInputModel>(typeof(ProgramTemplateListModel), typeof(Pagination)).HasName("[sp.ProgramTemplate.GetList_PB]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ProgramTemplatePagination
            {
                ProgramTemplate = rl.ToList<ProgramTemplateListModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }
        public ProgramTemplateLookupPagination ProgramTemplateLookup(ProgramTemplateLookupInputModel searchModel)
        {
            var sp = new StoredProc<ProgramTemplateLookupInputModel>(typeof(ProgramTemplateLookupModel), typeof(Pagination)).HasName("[sp.ProgramTemplate.GetLookup]");
            var rl = _ppnStoredProcs.ExecSp(sp, searchModel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new ProgramTemplateLookupPagination
            {
                ProgramTemplate = rl.ToList<ProgramTemplateLookupModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public ProgramTemplateDetail ProgramTemplateGetDetails(int pBTemplateId, int requestingUserId, string rootUrl = "",int? userId=0)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ProgramTemplateDetail)).HasName("[sp.ProgramTemplate.GetDetail]");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@PBTemplateId", pBTemplateId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@UserId", userId);
            p[3] = new SqlParameter("@RootUrl", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ProgramTemplateDetail>().FirstOrDefault();
            return data;
        }

        public ProgramTemplateDetail ProgramTemplateGetDetailsForPlayer(Int64 eventMetaId, int requestingUserId, string rootUrl = "", int? userId = 0)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ProgramTemplateDetail)).HasName("[sp.ProgramTemplate.GetDetailForPlayer]");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@RootUrl", rootUrl);
            p[3] = new SqlParameter("@UserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ProgramTemplateDetail>().FirstOrDefault();
            return data;
        }

        public void ProgramTemplateCheckPermission(int pbTemplateId, int requestingUserId, ref bool readPermission, ref bool writePermission, ref bool deletePermission, ref bool isTemplateUsed,int? userId=0)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(ProgramTemplateDetail)).HasName("[sp.ProgramTemplate.CheckPermission]");
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@PBTemplateId", pbTemplateId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@UserId", userId);
            p[3] = new SqlParameter("@ReadPermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@WritePermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@DeletePermission", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("IsProgramTemplateUsed", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            bool.TryParse(p[3].Value.ToString(), out readPermission);
            bool.TryParse(p[4].Value.ToString(), out writePermission);
            bool.TryParse(p[5].Value.ToString(), out deletePermission);
            bool.TryParse(p[6].Value.ToString(), out isTemplateUsed);
        }


        public void CheckIsAdminOfEventOrg(int userId, int? eventMetaId, ref bool IsAdminOfEventOrg)
        {
            var sp = new StoredProc<OrgInputModel>().HasName("[sp.EventCoach.IsAdminOfEventOrg]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@IsAdminOfEventOrg", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };
           
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            bool.TryParse(p[2].Value.ToString(), out IsAdminOfEventOrg);
        }
        public void PlayerActivityMeasurementLog(ref PlayerActivityMeasurementLogInputModel model)
        {
            var sp = new StoredProc<PlayerActivityMeasurementLogInputModel>().HasName("[PB.PlayerActivityMeasurement.Log]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void PlayerActivityMeasurementEvaluationUpdate(ref PlayerActivityMeasurementEvaluationInputModel model)
        {
            var sp = new StoredProc<PlayerActivityMeasurementEvaluationInputModel>().HasName("[PB.PlayerActivityMeasurement.Evaluation]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void PlayerDailyActivityLogUpdate(ref PlayerDailyActivityLog_UpdateInput input)
        {
            var sp = new StoredProc<PlayerDailyActivityLog_UpdateInput>().HasName("[sp.PlayerDailyActivityLog.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

        public PlayerDailyActivityLogPaginationModel PlayerDailyActivityLogGet(PlayerDailyActivityLog_GetInput input)
        {
            var sp = new StoredProc<PlayerDailyActivityLog_GetInput>(typeof(PlayerDailyActivityLogModel), typeof(Pagination)).HasName("[sp.PlayerDailyActivityLog.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new PlayerDailyActivityLogPaginationModel
            {
                DailyActivityLog = rl.ToList<PlayerDailyActivityLogModel>(),
                Pagination = paginationItm
            };
            return data;
        }


        public List<ActivityReportDetail> GetActivityDetailsByPBTemplateId(int id, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@PBTemplateId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sp =
                new StoredProc<MySelectModel>(typeof(ActivityReportDetail)).HasName("[sp.GetActivityDetailsByPBTemplateId]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ActivityReportDetail>();
        }

        public void PlayerActivityGroupNoteUpdate(ref PlayerActivityGroupNote_SpInputModel input)
        {
            var sp = new StoredProc<PlayerActivityGroupNote_SpInputModel>().HasName("[sp.PlayerActivityGroupNote.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

        public void PlayerActivityNoteUpdate(ref PlayerActivityNote_SpInputModel input)
        {
            var sp = new StoredProc<PlayerActivityNote_SpInputModel>().HasName("[sp.PlayerActivityNote.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

        public PlayerActivityNote GetPlayerActivityNote(PlayerActivityNote_SpGetInputModel model)
        {
            var sp = new StoredProc<PlayerActivityNote_SpGetInputModel>(typeof(PlayerActivityNote)).HasName("[sp.PlayerActivityNote.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
           
            return rl.ToList<PlayerActivityNote>().FirstOrDefault();
        }

        public void PbTemplateCoachSummaryUpdate(ref PbTemplateCoachSummary_SpInputModel model)
        {
            var sp = new StoredProc<PbTemplateCoachSummary_SpInputModel>().HasName("[sp.PBTemplateCoachSummary.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public PbTemplateCoachSummary GetPbTemplateCoachSummary(int tryoutId, int requestingUserId)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(PbTemplateCoachSummary)).HasName("[sp.PBTemplateCoachSummary.Get]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@TryoutId", tryoutId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<PbTemplateCoachSummary>().FirstOrDefault();
            return data;
        }

        public List<PlayerActivityLogAllowedModel> PlayerActivityLogAllowedGet(int orgId, int userId = 0)
        {
            var sp = new StoredProc<OrgGetInput>(typeof(PlayerActivityLogAllowedModel)).HasName("[Sp.PlayerActivityLogAllowed.Get]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<PlayerActivityLogAllowedModel>().ToList();
            return data;
        }

        public void CopyProgramToOrganization(ref CopyProgramToOrg_SpInputModel model)
        {
            var sp = new StoredProc<CopyProgramToOrg_SpInputModel>().HasName("[sp.ProgramTemplate.Copy]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
    }
}
