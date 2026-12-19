using System;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using PPN.Entities.StoredProcedures.Models.Team;
using PPN.Entities.StoredProcedures.Models.Sports;
using PPN.Entities.StoredProcedures.Models.User;
using PPN.Entities.StoredProcedures.Notification;
using System.Data.Entity;

namespace PPN.Service.User
{
    public interface IUserProfileService : IService<UserProfile>
    {
        OrgUserKPMModel GetKpmModel(int sportsId = 0, int kpmId = 0, int userId = 0, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0);
        void UpdateUserKpm(ref OrgKPMBase_UpdateInput kpmBase);

        List<PlayerOrganizationAndTeamModel> GetPlayerOrganizationAndTeam(ref PlayerOrganizationAndTeamGetInputModel model);
        List<TeamGroupBySeason> GetTeamGroupBySeason(TeamGroupBySeasonGetInputModel model);
        List<TeamModel> GetMyTeams(int userId, int seasonId = 0, int seasonTeamId = 0, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string rootUrl = "", bool showDeleted = false, int sportsId = 0);
        MyTeamsModel GetMyTeamDetails(int userId, int seasonTeamId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string rootUrl = "", bool showDeleted = false);
        void UpdateMyTeamInfo(int userId, int seasonTeamId, string memberType, int? jerseyNumber, ref string msgType, ref string msgText);
        void SeasonTeamJerseyUpdate(ref string msgType, ref string msgText, int playerId = 0, int seasonTeamId = 0, int organizationId = 0, int jerseyNumber = 0, int requestingUserId = 0);

        PlayerPublicProfile GetPlayerPublicProfile(PlayerPublicProfileGetInputModel input);

        PlayerPublicProfile GetPlayerPublicProfile(int userid, int requestingUserId, string rootUrl, int organizationId = 0, int sportsId = 0);
        CoachPublicProfile GetCoachPublicProfile(int userid, int requestingUserId, string rootUrl, int orgId, int seasonId = 0);

        void GetCoachRoles(int userId, int requestingUserId, int orgId, ref string rolesJson);

        UserUnavailableModel UserUnavailableGet(int userid, int requestingUserId, int? sportsId, int? organizationId, string userTimezone = "");

        UserUnavailableModel UserUnavailableGet(UserUnavailableInputGetModel model);

        void GetPlayerSportsJson(int userid, int requestingUserId, ref string sportsJson);

        void GetDocumentValidation(int userid, int documenttypeId, ref string msgType, ref string msgText);

        //ChangeUserAvailability April 2 2015 - by sunil 
        void ChangeUserAvailability(int userId, Int16 availableId, DateTime? fromDate, DateTime? toDate, string remarks, int createdBy, DateTime createdDate, ref string msgType, ref string msgText);
        void ChangeUserAvailabilityAvailable(ref ChangeUserAvailabilityAvailableInputModel model);

        void UpdateUserAvailability(ref UserUnavailableNoteUpdateInputModel model);
        List<UnAvailableNotifEntModel> GetCoachesForUnavailableEvent(int userId, DateTime unavailableFrom, DateTime unavailableTo);
        List<SeasonTeamCoachNotification> GetPlayerSeasonTeamCoaches(int playerUserId, int? sportsId);

        CoachPerformanceCenterStatModel GetCoachStats(int orgId, int seasonId, int requestingUserId);

        ProfileCompletionReport GetPlayerProfileCompletionReport(int userId);
        UserBasicInfo GetUserBasicInfo(int userId);
        bool CheckEmailVerified(int userId);

        void UserProfileInactivate(int userId, int requestingUserId, ref string msgType, ref string msgText);
    }



    public class UserProfileService : Service<UserProfile>, IUserProfileService
    {

        private readonly PPNContextSp _ppnStoredProcs;

        //private readonly StoredProc<UserBasicSettingInput> _orgGet = new StoredProc<UserBasicSettingInput>(typeof(PPNBasicSettingsModel), typeof(PPNBioMetricSettingsModel)).HasName("[sp.UserBasicSettings.Get]");

        private readonly StoredProc<OrgKPMBase_UpdateInput> _kpmBaseUpdate = new StoredProc<OrgKPMBase_UpdateInput>().HasName("[sp.OrgKPMBase.Update]");


        #region GET MY Teams for both Coach and players
        private readonly StoredProc _myTeamGetDetailsSp = new StoredProc("[sp.MyTeam.GetDetails]", typeof(MyTeamsDetails), typeof(OrgCoachConfigurationModel), typeof(TeamPlayerModel));
        private readonly StoredProc _myTeamInfoUpdateSp = new StoredProc("[sp.MyTeamInfo.Update]");

        private readonly StoredProc _getDocumentValidationSp = new StoredProc("[sp.UserDocValidation.Get]");
        #endregion


        private readonly StoredProc _coachesForUnavailableEventsSp = new StoredProc("[sp.MyOrganizationCoachesForAbsentEvent.Get]", typeof(UnAvailableNotifEntModel));
        private readonly StoredProc _getPlayerPublicProfile = new StoredProc("[sp.PlayerPublicProfile.get]", typeof(PlayerPublicProfile));
        private readonly StoredProc _getCoachPublicProfile = new StoredProc("[sp.CoachPublicProfile.get]", typeof(CoachPublicProfile));
        public UserProfileService(IRepositoryAsync<UserProfile> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public override void Insert(UserProfile entity)
        {
            // e.g. add business logic here before inserting
            base.Insert(entity);

        }


        #region KPM New


        #endregion

        // Get User KPM Settings
        public OrgUserKPMModel GetKpmModel(int sportsId = 0, int kpmId = 0, int userId = 0, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0)
        {
            var input = new OrgKPMBase_GetInput
            {
                KPMId = kpmId,
                SportsId = sportsId,
                UserId = userId,
                OrganizationId = organizationId,
                PageNumber = pageNumber,
                PageSize = pageSize,
                ShowAll = showAll
            };

            var sp = new StoredProc<OrgKPMBase_GetInput>(typeof(KPMPPcenterModel), typeof(Pagination)).HasName("[sp.OrgKPMBase.Get]");
            var rl = _ppnStoredProcs.ExecSp<OrgKPMBase_GetInput>(sp, input);
            var kpmModel = new OrgUserKPMModel
            {
                KPMPCenter = rl.ToList<KPMPPcenterModel>(),
                KPMCenter_Pagination = rl.ToList<Pagination>()[0]
            };

            return kpmModel;
        }

        public UserBasicInfo GetUserBasicInfo (int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var sp = new StoredProc("[sp.GetUserBasicInfo]", typeof(UserBasicInfo));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<UserBasicInfo>().FirstOrDefault();
        }

        public void UpdateUserKpm(ref OrgKPMBase_UpdateInput kpmBase)
        {
            _ppnStoredProcs.ExecSp<OrgKPMBase_UpdateInput>(_kpmBaseUpdate, kpmBase);
        }

        public List<PlayerOrganizationAndTeamModel> GetPlayerOrganizationAndTeam(ref PlayerOrganizationAndTeamGetInputModel model)
        {
            var sp = new StoredProc<PlayerOrganizationAndTeamGetInputModel>(typeof(PlayerOrganizationAndTeamModel)).HasName("[sp.OrgPlayer.OrganizationAndTeam]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<PlayerOrganizationAndTeamModel>();

        }

        public List<TeamGroupBySeason> GetTeamGroupBySeason(TeamGroupBySeasonGetInputModel model)
        {
            var sp = new StoredProc<TeamGroupBySeasonGetInputModel>(typeof(TeamGroupBySeason)).HasName("[sp.CoachMyTeams.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<TeamGroupBySeason>();
        }

        //public void KpmUpdate(ref KpmCategoryUpdateInputModel model)
        //{
        //    var sp = new StoredProc<KpmCategoryUpdateInputModel>().HasName("[Kpm.KpmCategory.Update]");
        //    _ppnStoredProcs.ExecSp<KpmCategoryUpdateInputModel>(sp, model);
        //}

        public List<TeamModel> GetMyTeams(int userId, int seasonId = 0, int seasonTeamId = 0, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string rootUrl = "", bool showDeleted = false, int sportsId = 0)
        {

            var p = new SqlParameter[10];
            p[0] = new SqlParameter("@OrganizationID", organizationId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@DefaultSeasonTeamId", seasonTeamId);
            p[3] = new SqlParameter("@PageNumber", pageNumber);
            p[4] = new SqlParameter("@RootUrl", rootUrl);
            p[5] = new SqlParameter("@PageSize", pageSize);
            p[6] = new SqlParameter("@ShowDeleted", showDeleted);
            p[7] = new SqlParameter("@ShowAll", showAll);
            p[8] = new SqlParameter("@SeasonId", seasonId);
            p[9] = new SqlParameter("@SportsId", sportsId);

            var sp = new StoredProc("[sp.MyTeams.Get]", typeof(TeamModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<TeamModel>();
        }

        public MyTeamsModel GetMyTeamDetails(int userId, int seasonTeamId = 0, int pageNumber = 1, int pageSize = 20,
            int showAll = 0, string rootUrl = "", bool showDeleted = false)
        {
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@DefaultSeasonTeamId", seasonTeamId);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@RootUrl", rootUrl);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowDeleted", showDeleted);
            p[6] = new SqlParameter("@ShowAll", showAll);
            var rl = _ppnStoredProcs.ExecSp(_myTeamGetDetailsSp, p);
            var data = rl.ToList<MyTeamsDetails>();
            MyTeamsDetails teamsDetails = null;
            if (data.Count > 0) { teamsDetails = data[0]; }

            var orgP = new MyTeamsModel
            {
                CoachList = rl.ToList<OrgCoachConfigurationModel>(),
                TeamPlayers = rl.ToList<TeamPlayerModel>(),
                TeamDetails = teamsDetails
            };
            return orgP;
        }

        public void UpdateMyTeamInfo(int userId, int seasonTeamId, string memberType, int? jerseyNumber, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[2] = new SqlParameter("@MemberType", memberType);
            p[3] = new SqlParameter("@JerseyNumber", jerseyNumber);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_myTeamInfoUpdateSp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void SeasonTeamJerseyUpdate(ref string msgType, ref string msgText, int playerId = 0, int seasonTeamId = 0,
            int organizationId = 0, int jerseyNumber = 0, int requestingUserId = 0)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@PlayerId", playerId);
            p[1] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[2] = new SqlParameter("@OrganizationId", organizationId);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@JerseyNumber", jerseyNumber);

            p[5] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[6] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.SeasonTeamJersey.Update]");
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[5].Value.ToString();
            msgText = p[6].Value.ToString();
        }

        public PlayerPublicProfile GetPlayerPublicProfile(PlayerPublicProfileGetInputModel input)
        {
            var sp = new StoredProc<PlayerPublicProfileGetInputModel>(typeof(PlayerPublicProfile)).HasName("[sp.PlayerPublicProfile.get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<PlayerPublicProfile>().FirstOrDefault();
        }

        public PlayerPublicProfile GetPlayerPublicProfile(int userid, int requestingUserId, string rootUrl, int organizationId = 0, int sportsId = 0)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@OrganizationId", organizationId);
            p[4] = new SqlParameter("@SportId", sportsId);
            var rl = _ppnStoredProcs.ExecSp(_getPlayerPublicProfile, p);
            return rl.ToList<PlayerPublicProfile>().FirstOrDefault();
        }

        public UserUnavailableModel UserUnavailableGet(UserUnavailableInputGetModel model)
        {
            var sp = new StoredProc<UserUnavailableInputGetModel>(typeof(UserUnavailableModel)).HasName("[sp.UserUnavailableNote.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<UserUnavailableModel>().FirstOrDefault();
        }

        public UserUnavailableModel UserUnavailableGet(int userid, int requestingUserId, int? sportsId, int? organizationId, string userTimezone = "")
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@SportsId", sportsId);
            p[3] = new SqlParameter("@OrganizationId", organizationId);
            p[4] = new SqlParameter("@TimeZoneIdentifier", userTimezone);

            var sp = new StoredProc("[sp.UserUnavailableNote.Get]", typeof(UserUnavailableModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<UserUnavailableModel>().FirstOrDefault();
        }

        public CoachPublicProfile GetCoachPublicProfile(int userid, int requestingUserId, string rootUrl, int orgId, int seasonId = 0)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@OrganizationId", orgId);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@SeasonId", seasonId);
            var rl = _ppnStoredProcs.ExecSp(_getCoachPublicProfile, p);
            return rl.ToList<CoachPublicProfile>().FirstOrDefault();
        }

        public void GetCoachRoles(int userId, int requestingUserId, int orgId, ref string rolesJson)
        {
            var orgCoachLookupJson = new StoredProc("[sp.CoachRoleList.GetJSON]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@OrganizationId", orgId);
            p[2] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 800000) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(orgCoachLookupJson, 240, p);
            rolesJson = p[2].Value.ToString();
        }

        public void GetPlayerSportsJson(int userid, int requestingUserId, ref string sportsJson)
        {
            var playerSportsListjson = new StoredProc("[sp.PlayerSportsList.GetJSON]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);

            _ppnStoredProcs.ExecSp(playerSportsListjson, p);
            sportsJson = p[1].Value.ToString();
        }

        public void GetDocumentValidation(int userid, int documenttypeId, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@DocumentTypeId", documenttypeId);


            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_getDocumentValidationSp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public void UserProfileInactivate(int userId, int requestingUserId, ref string msgType, ref string msgText)
        {
            var _playerDeleteProfile = new StoredProc("[UserProfile.Inactivate]");

            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_playerDeleteProfile, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }


        public void UpdateUserAvailability(ref UserUnavailableNoteUpdateInputModel model)
        {
            var sp = new StoredProc<UserUnavailableNoteUpdateInputModel>().HasName("[sp.UserUnavailableNote.Update]");
            _ppnStoredProcs.ExecSp<UserUnavailableNoteUpdateInputModel>(sp, model);
        }

        public void ChangeUserAvailability(int userId, Int16 availableId, DateTime? fromDate, DateTime? toDate, string remarks,
            int createdBy, DateTime createdDate, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[10];
            p[0] = new SqlParameter("@ActionType", "ADD");
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@AvailableId", availableId);
            p[3] = new SqlParameter("@FromDate", fromDate);
            p[4] = new SqlParameter("@ToDate", toDate);
            p[5] = new SqlParameter("@Remarks", remarks);
            p[6] = new SqlParameter("@CreatedBy", createdBy);
            p[7] = new SqlParameter("@CreatedDate", createdDate);

            p[8] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10)
            {
                Direction = ParameterDirection.Output
            };
            p[9] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500)
            {
                Direction = ParameterDirection.Output
            };
            var ChangeUserAvailabilitySp = new StoredProc("[sp.UserUnavailableNote.Update]");
            _ppnStoredProcs.ExecSp(ChangeUserAvailabilitySp, p);
            msgType = p[8].Value.ToString();
            msgText = p[9].Value.ToString();
        }

        public void ChangeUserAvailabilityAvailable(ref ChangeUserAvailabilityAvailableInputModel model)
        {
            var sp = new StoredProc<ChangeUserAvailabilityAvailableInputModel>().HasName("[sp.UserUnavailableNote.Update]");
            _ppnStoredProcs.ExecSp<ChangeUserAvailabilityAvailableInputModel>(sp, model);

        }

        public List<UnAvailableNotifEntModel> GetCoachesForUnavailableEvent(int userId, DateTime unavailableFrom, DateTime unavailableTo)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@UnAvailableFrom", unavailableFrom);
            p[2] = new SqlParameter("@UnAvailableTo", unavailableTo);

            var rl = _ppnStoredProcs.ExecSp(_coachesForUnavailableEventsSp, p);
            return rl.ToList<UnAvailableNotifEntModel>();
        }

        public List<SeasonTeamCoachNotification> GetPlayerSeasonTeamCoaches(int playerUserId, int? sportsId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", playerUserId);
            p[1] = new SqlParameter("@SportsId", sportsId);

            var sp = new StoredProc("[sp.MyTeamsCoaches.Get]", typeof(SeasonTeamCoachNotification));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<SeasonTeamCoachNotification>();
        }

        public CoachPerformanceCenterStatModel GetCoachStats(int orgId, int seasonId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@SeasonId", seasonId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);

            var sp = new StoredProc("[sp.CoachPerformanceCenterStat.get]", typeof(CoachPerformanceCenterStatModel));
            var rl = _ppnStoredProcs.ExecSp(sp, 240, p);
            return rl.ToList<CoachPerformanceCenterStatModel>().FirstOrDefault();
        }

        public ProfileCompletionReport GetPlayerProfileCompletionReport(int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);

            var sp = new StoredProc("[PC.ProfileCompletionReport.Get]", typeof(ProfileWeightageResult), typeof(ProfileCompletionResult));
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var result = new ProfileCompletionReport
            {
                ProfileWeightageResult = rl.ToList<ProfileWeightageResult>(),
                ProfileCompletionResult = rl.ToList<ProfileCompletionResult>()[0]
            };

            return result;

        }

        public bool CheckEmailVerified(int userId)
        {
            bool isEmailVerified = false;

            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@IsEmailVerified", SqlDbType.Bit)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.CheckEmailVerified]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            if (p[1].Value.ToString().ToLower() == "true")
                isEmailVerified = true;
            else if (p[1].Value.ToString().ToLower() == "false")
                isEmailVerified = false;

            return isEmailVerified;
        }
    }


    public interface IUnverifiedPlayerService : IService<UnverifiedPlayer>
    {
    }

    public class UnverifiedPlayerService : Service<UnverifiedPlayer>, IUnverifiedPlayerService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public UnverifiedPlayerService(IRepositoryAsync<UnverifiedPlayer> repository)
           : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public override void Update(UnverifiedPlayer entity)
        {
            // e.g. add business logic here before inserting
            base.Update(entity);
        }

    }
}
