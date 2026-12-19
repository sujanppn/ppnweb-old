using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Survey;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Service.Pattern;
using Repository.Pattern.Repositories;
using PPN.Entities.Models.Survey;
using PPN.Entities.StoredProcedures.Models;

namespace PPN.Service.Survey
{

    public interface ISurveyService : IService<PPN.Entities.Models.Survey.Survey>
    {
        List<SurveySelectModel> GetSurveyListSelect(int organizationId, int requestingUserId, int surveyId = 0, bool showUsage = false);
        void UserSurveyAnswersUpdate(ref UserSurveyAnswersInputModel model);

        void UserSurveySkipUpdate(ref SurveySkipUpdateInputModel model);

        List<IdList> SurveyPendingUsersGet(ref PendingSurveyReminderGetInputModel input);
        SurveyQuestionJsonModel GetUserSurveyQuestion(int eventMetaId, int surveyId, int requestingUserId, ref string msgType, ref string msgText);

        string GetSurveyQuestion(int surveyId, int requestingUserId);


        EventMetaWithSurveyPagination GetEventMetaWithSurvey(EventMetaWithSurveyGetInputModel model);
        SurveyUserListPagination GetSurveyUserList(SurveyUserListGetInputModel model);

        void GetUserSurveyAns(int userSurveyId, int requestingUserId, ref string surveyQuestionAnsJson);

        List<SurveyReminderEventsModel> GetSurveyReminderEvents(string reminderType);

        List<SurveyReminderUsersModel> GetSurveyReminderUsers(Int64 eventMetaId);

        void SurveyReminderLogUpdate(Int64 eventMetaId, string reminderType);

        void SurveyCopy(SurveyCopyViewModel model, ref string msgType, ref string msgText);

        SurveyAdminNotificationModel GetSurveyInjuryNotificationModel(SurveyAdminNotification_InputModel input);

        List<SurveyComplianceReportGetModel> GetSurveyComplianceReport(SurveyComplianceReport_InputSpModel model);

        SurveyQuestionJsonModel GetUserSurveyQuestionV2(int eventMetaId, int surveyId, int requestingUserId, ref string msgType,
           ref string msgText);

        void GetUserSurveyAnsV2(int userSurveyId, int requestingUserId, ref string surveyQuestionAnsJson);
        List<SurveyAdminSideModel> GetSurveyListAdminSide();
    }

    public class SurveyService : Service<PPN.Entities.Models.Survey.Survey>, ISurveyService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public SurveyService(IRepositoryAsync<PPN.Entities.Models.Survey.Survey> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }


        public List<SurveySelectModel> GetSurveyListSelect(int organizationId, int requestingUserId, int surveyId = 0, bool showUsage = false)
        {
            var sp = new StoredProc("[sp.SurveyList.Select]", typeof(SurveySelectModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SurveyId", surveyId);
            p[3] = new SqlParameter("@ShowUsage", showUsage);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<SurveySelectModel>().ToList();
            return data;
        }

        public void UserSurveyAnswersUpdate(ref UserSurveyAnswersInputModel model)
        {
            var sp = new StoredProc<UserSurveyAnswersInputModel>().HasName("[sp.UserSurveyAns.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void UserSurveySkipUpdate(ref SurveySkipUpdateInputModel model)
        {
            var sp = new StoredProc<SurveySkipUpdateInputModel>().HasName("[sp.SkipSurvey.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<IdList> SurveyPendingUsersGet(ref PendingSurveyReminderGetInputModel input)
        {
            var sp = new StoredProc<PendingSurveyReminderGetInputModel>(typeof(IdList)).HasName("[sp.SurveyPendingUserList.get]");
            var rl= _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<IdList>();
        }

        public SurveyQuestionJsonModel GetUserSurveyQuestion(int eventMetaId, int surveyId, int requestingUserId, ref string msgType,
            ref string msgText)
        {
            var sp = new StoredProc("[sp.UserSurveyQuestion.get]", typeof(SurveyQuestionJsonModel));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SurveyId", surveyId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
            if (msgType == "OK")
                return rl.ToList<SurveyQuestionJsonModel>().FirstOrDefault();
            return null;
        }


        public SurveyQuestionJsonModel GetUserSurveyQuestionV2(int eventMetaId, int surveyId, int requestingUserId, ref string msgType,
            ref string msgText)
        {
            var sp = new StoredProc("[sp.UserSurveyQuestion.get_V2]", typeof(SurveyQuestionJsonModel));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SurveyId", surveyId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
            if (msgType == "OK")
                return rl.ToList<SurveyQuestionJsonModel>().FirstOrDefault();
            return null;
        }

        public string GetSurveyQuestion(int surveyId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.SurveyQuestion.get]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@SurveyId", surveyId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SurveyQuestionJson", SqlDbType.VarChar, -1)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return p[2].Value.ToString();
        }

        public EventMetaWithSurveyPagination GetEventMetaWithSurvey(EventMetaWithSurveyGetInputModel model)
        {
            var sp = new StoredProc<EventMetaWithSurveyGetInputModel>(typeof(EventMetaWithSurveyModel), typeof(Pagination)).HasName("[sp.EventMetaWithSurvey.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new EventMetaWithSurveyPagination
            {
                EventMetaWithSurveyModel = rl.ToList<EventMetaWithSurveyModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public SurveyUserListPagination GetSurveyUserList(SurveyUserListGetInputModel model)
        {
            var sp = new StoredProc<SurveyUserListGetInputModel>(typeof(SurveyUserListModel), typeof(Pagination)).HasName("[sp.SurveyUserList.get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new SurveyUserListPagination
            {
                SurveyUserListModel = rl.ToList<SurveyUserListModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public void GetUserSurveyAns(int userSurveyId, int requestingUserId, ref string surveyQuestionAnsJson)
        {
            if (surveyQuestionAnsJson == null) throw new ArgumentNullException("surveyQuestionAnsJson");
            var sp = new StoredProc("[sp.UserSurveyAns.get]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserSurveyId", userSurveyId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            p[2] = new SqlParameter("@SurveyQuestionAnsJson", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(sp, p);
            surveyQuestionAnsJson = p[2].Value.ToString();

        }


        public void GetUserSurveyAnsV2(int userSurveyId, int requestingUserId, ref string surveyQuestionAnsJson)
        {
            if (surveyQuestionAnsJson == null) throw new ArgumentNullException("surveyQuestionAnsJson");
            var sp = new StoredProc("[sp.UserSurveyAns.get_V2]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserSurveyId", userSurveyId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SurveyQuestionAnsJson", SqlDbType.VarChar, 800000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(sp, p);
            surveyQuestionAnsJson = p[2].Value.ToString();
        }

        public List<SurveyReminderEventsModel> GetSurveyReminderEvents(string reminderType)
        {
            var sp = new StoredProc("[sp.SurveyReminderEvents]", typeof(SurveyReminderEventsModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@ReminderType", reminderType);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<SurveyReminderEventsModel>();

        }

        public List<SurveyAdminSideModel> GetSurveyListAdminSide()
        {
            var sp = new StoredProc("[sp.SurveyListAdminSide.Get]", typeof(SurveyAdminSideModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<SurveyAdminSideModel>();
        }

        public List<SurveyReminderUsersModel> GetSurveyReminderUsers(long eventMetaId)
        {
            var sp = new StoredProc("[sp.SurveyReminderUsers]", typeof(SurveyReminderUsersModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<SurveyReminderUsersModel>();
        }

        public void SurveyReminderLogUpdate(long eventMetaId, string reminderType)
        {
            var sp = new StoredProc("[sp.SurveyReminderLog.Update]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@ReminderType", reminderType);
            _ppnStoredProcs.ExecSp(sp, p);
        }


        public void SurveyCopy(SurveyCopyViewModel model, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[4];

            p[0] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[1] = new SqlParameter("@SurveyId", model.SurveyId);
           
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

          

            //Copy Previous season team 
            var sp = new StoredProc("[sp.Survey.CopyNew]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public SurveyAdminNotificationModel GetSurveyInjuryNotificationModel(SurveyAdminNotification_InputModel input)
        {
            var sp = new StoredProc<SurveyAdminNotification_InputModel>(typeof(SurveyAdminNotificationModel)).HasName("[sp.SurveyInjuryNotificationModel.get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var returnModel = rl.ToList<SurveyAdminNotificationModel>().FirstOrDefault();
            return returnModel;
        }

        public List<SurveyComplianceReportGetModel> GetSurveyComplianceReport(SurveyComplianceReport_InputSpModel model)
        {
            var sp = new StoredProc<SurveyComplianceReport_InputSpModel>(typeof(SurveyComplianceReportGetModel)).HasName("[rep.Survey.ComplianceReport]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<SurveyComplianceReportGetModel>();

        }
    }

    public interface ISurveyQuestionService : IService<SurveyQuestion>
    { 
    
    }

    public class SurveyQuestionService : Service<SurveyQuestion>, ISurveyQuestionService
    {
        public SurveyQuestionService(IRepositoryAsync<SurveyQuestion> repository)
            : base(repository)
        {

        }
    }

    public interface IUserSurveyAnsService : IService<UserSurveyAns>
    {

    }

    public class UserSurveyAnsService : Service<UserSurveyAns>, IUserSurveyAnsService
    {
        public UserSurveyAnsService(IRepositoryAsync<UserSurveyAns> repository)
            : base(repository)
        {

        }
    }

    public interface ISurveyQuestionTypeService : IService<QuestionType>
    {

    }

    public class SurveyQuestionTypeService : Service<QuestionType>, ISurveyQuestionTypeService
    {
        public SurveyQuestionTypeService(IRepositoryAsync<QuestionType> repository)
            : base(repository)
        {

        }
    }


    public interface ISurveyQuestionOptionService : IService<QuestionOption>
    {

    }

    public class SurveyQuestionOptionService : Service<QuestionOption>, ISurveyQuestionOptionService
    {
        public SurveyQuestionOptionService(IRepositoryAsync<QuestionOption> repository)
            : base(repository)
        {

        }
    }

}
