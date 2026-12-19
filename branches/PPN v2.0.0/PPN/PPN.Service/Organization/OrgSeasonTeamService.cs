using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Team;
using Repository.Pattern.Repositories;
using Service.Pattern;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.GameManagement;

namespace PPN.Service.Organization
{

    public interface IOrgSeasonTeamService : IService<OrgSeasonTeam>
    {
        void InsertOrgSeasonTeamBulk(ref OrgSeasonTeamBulkAdd orgseasonTeambulk);
        void InsertUpdateOrgSeasonTeam(ref OrgSeasonTeamUpdateInput orgseasonTeam);


        OrgSeasonTeamModelPagination GetOrgSeasonTeamModels(ref ReturnMessageModel model, OrgSeasonTeamGetInput inputmodel);
        OrgLeagueStandingsTeamModelPagination GetOrgLeagueStandingsModels(ref ReturnMessageModel model, OrgLeagueStandingsGetInput inputmodel);

        SeasonTeamUniformInfo GetOrgSeasonTeamUniform(int seasonTeamId);

        List<MySelectModel> GetOrgActiveSeasonTeams(int requestingUserId, int orgId, int? seasonId, bool showDistinctTeam);

        //  IList<OrgSeasonTeamModel> GetOrgSeasonTeamModels(ref ReturnMessageModel model,int requestingUserId, int seasonTeamId = 0, int seasonId = 0, int organizationId = 0, Int16 seasonYear = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string rootUrl = "");
        OrgSeasonTeamConfigurationModel GetSeasonTeamDetailsById(int seasonTeamId, int userId, string rootUrl = "");
        void InsertUpdateDeleteSeasonCoach(ref SeasonTeamCoachUpdateInput orgseasonTeam);
        //Add players into season team roster
        void InsertUpdateSeasonTeamRoster(int userId, int createdBy, DateTime createdDate, int seasonTeamId, string rosterXml, ref string msgType, ref string msgText, string rosterStatusType, string lineUpCardXml, string defaultFormation = "");
        //get player tracker by season 
        PlayerTrackerTeamModel GetCurrentSeasonTeams(int requestingUserId, int organizationId, string rootUrl = "");
        //  PlayerTrackerModel_Pagination GetPlayerTrackerBySeasonTeam(PlayerTrackerInputModel model);
        IList<TeamMemberModel> GetTeamMember(int teamId, int userId);

        List<OrgEligibleCriteria> GetOrgEligibleCriteria(int requestingUserId, int organizationId);

        //New Player T
        PlayerTrackerPaginationModel PlayerTrackerGet(PlayerTrackerInputModel model);

        void SavePlayerTracker(PlayerTrackerUpdateModel model, int userId, ref string msgType, ref string msgText);

        PlayerTrackerEligibility_Pagination GetPlayerTrackerEligibilitBySeasonTeam(PlayerTrackerEligibilityInputModel model);
        void GetPlayerTrackerLookUpJson(int requestingUserId, ref string lookupJson, int seasonId = 0, int playerId = 0);
        List<RosterApprovalModel> GetRosterApprovalList(int requestingUserId, int organizationId, string rootUrl = "");
        //Get Game Roster Approval by sundar 
        List<GameRosterApprovalModel> GetGameRosterApprovalList(int requestingUserId, int organizationId, int seasonId, string rootUrl = "");
        void GameRosterApprovalUpdate(Int64 GameRosterId, int requestingUserId, string RosterStatus, string Note, ref string msgType, ref string msgText);
        List<RosterApprovalNotesModel> GetRosterApprovalNotesList(int requestingUserId, int seasonTeamId, string timezone = "");

        void TeamRosterApprovalUpdate(TeamRosterApprovalUpdateModel model, int requestingUserId, ref string msgType, ref string msgText);


        SeasonTeamInfo GetSeasonTeamInfoById(int seasonTeamId);

        OrgGameRosterConfigurationModel GetGameRosterDetails(int eventMetaId, int userId, string orderList, string rootUrl = "");
        List<LineUpCardModel> GetGameRosterLineUpCard(int eventMetaId, int userId, string rootUrl = "", bool isOfOpponentTeam = false);


        void GameRosterUpdate(GameRosterUpdateInputModel model, ref string msgType, ref string msgText);

        void GameRosterCoachUpdate(ref GameRosterCoachInputUpdateModel gameRosterCoach);
        OrgGameCoach GetOrgCoachesForGameRoster(CoachListFilterModel model);
        List<GameRosterCoach> GetGameRosterCoaches(int gameRosterId, int requestingUserId);

        List<SeasonTeamCoach> GetSeasonTeamCoaches(int seasonTeamId, int requestingUserId);

        List<SeasonTeamMember> GetSeasonTeamMembers(string seasonTeamIds);

        List<GameRosterPlayerUserId> GetGameRosterPlayerUserIds(int gameRosterId, int requestingUserId);
        GameRosterGeneralInfo GetGameRosterGeneralInfo(int gameRosterId, int requestingUserId);

        SeasonTeamPublicModel SeasonTeamGetPublic(SeasonTeamPublicGetInputModel model);
        LeagueSeasonTeamGameScoresPagination GetLeagueSeasonTeamGameScoresModel(LeagueSeasonTeamsGameScoresGetInput inputmodel);

    }

    public class OrgSeasonTeamService : Service<OrgSeasonTeam>, IOrgSeasonTeamService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        private readonly StoredProc<OrgSeasonTeamGetInput> _orgGet = new StoredProc<OrgSeasonTeamGetInput>(typeof(ReturnMessageModel), typeof(OrgSeasonTeamModel), typeof(Pagination), typeof(TeamLicenseTeamDetails)).HasName("[sp.OrgSeasonTeam.Get]");
        private readonly StoredProc<OrgLeagueStandingsGetInput> _orgLeagueStandingsGet = new StoredProc<OrgLeagueStandingsGetInput>(typeof(ReturnMessageModel), typeof(OrgLeagueStandingsTeamModel), typeof(Pagination)).HasName("[sp.StandingsDetails.Get]");
        private readonly StoredProc<LeagueSeasonTeamsGameScoresGetInput> _leagueSeasonTeamGameScoresGet = new StoredProc<LeagueSeasonTeamsGameScoresGetInput>(typeof(SeasonTeamGameScoresDetailsModel), typeof(Pagination)).HasName("[sp.LeagueSeasonTeamGameScores.Get]");
        private readonly StoredProc<OrgSeasonTeamBulkAdd> _orgSeasonTeamBulkAdd = new StoredProc<OrgSeasonTeamBulkAdd>().HasName("[sp.OrgSeasonTeam.InsertBulk]");
        private readonly StoredProc<OrgSeasonTeamUpdateInput> _orgSeasonTeamUpdate = new StoredProc<OrgSeasonTeamUpdateInput>().HasName("[sp.OrgSeasonTeam.Update]");
        // SP that Insert/Update Coaches for Season
        private readonly StoredProc<SeasonTeamCoachUpdateInput> _orgSeasonCoachUpdate = new StoredProc<SeasonTeamCoachUpdateInput>().HasName("[sp.SeasonTeamCoach.Update]");
        private readonly StoredProc _orgSeasonTeamConfiguration = new StoredProc("[sp.OrgSeasonTeam.GetDetailsByID_V2]", typeof(ReturnMessageModel), typeof(OrgSeasonTeamModel), typeof(OrgCoachConfigurationModel), typeof(OrgRosterPositionModel), typeof(OrgSeasonRosterPlayerModel), typeof(OrgPlayerConfigurationModel), typeof(SportWisePositionModel), typeof(LineUpCardModel));
        private readonly StoredProc _orginsertUpdateSeasonTeamRoster = new StoredProc("[sp.OrgSeasonTeamRoster.InsertBulk]");
        // private readonly StoredProc _getPlayerTrackerBySeasonTeamSp = new StoredProc("[sp.PlayerTrackerRoster.Get]", typeof(PlayerTrackerModel));
        // private readonly StoredProc<PlayerTrackerInputModel> _getPlayerTrackerBySeasonTeamSp = new StoredProc<PlayerTrackerInputModel>(typeof(PlayerTrackerModel), typeof(Pagination)).HasName("[sp.PlayerTrackerRoster.Get]");

        private readonly StoredProc<PlayerTrackerEligibilityInputModel> _getPlayerTrackerEligibilitySp = new StoredProc<PlayerTrackerEligibilityInputModel>(typeof(PlayerTrackerEligibility), typeof(Pagination)).HasName("[sp.PlayerTrackerEligibility_V2.Get]");


        private readonly StoredProc _getGetCurrentSeasonTeamsSp = new StoredProc("[sp.CurrentSeasonTeams.Get]", typeof(PlayerTrackerEligibleCriteria), typeof(TeamModel));

        private readonly StoredProc _savePlayerTrackerSp = new StoredProc("[sp.PlayerTracker.Update]");//GetGameRosterApproval

        private readonly StoredProc _getRosterApprovalListSp = new StoredProc("[sp.TeamRosterApproval.Get]");

        private readonly StoredProc _getGameRosterApproval = new StoredProc("[sp.GameRosterApproval.Get]");


        private readonly StoredProc _teamRosterApprovalUpdateSp = new StoredProc("[sp.TeamRosterApproval.save]");
        private readonly StoredProc _gameRosterApprovalUpdateSp = new StoredProc("[sp.gameRosterApproval.save]");

        private readonly StoredProc _getRosterApprovalListSpConfigurationSp = new StoredProc("[sp.OrgSeasonTeam.GetDetailsByID]", typeof(OrgSeasonTeamModel), typeof(OrgCoachConfigurationModel), typeof(OrgRosterPositionModel));
        private readonly StoredProc _getRosterApprovalNotesListSp = new StoredProc("[sp.TeamRosterApprovalNotes.Get]", typeof(RosterApprovalNotesModel));

        // private readonly StoredProc _getRosterApprovalListSp = new StoredProc("[sp.TeamRosterApproval.Get]", typeof(OrgSeasonTeamModel), typeof(OrgCoachConfigurationModel), typeof(OrgSeasonRosterPlayerrModel));
        //RosterApprovalModel

        public OrgSeasonTeamService(IRepositoryAsync<OrgSeasonTeam> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }


        #region Season Team Services

        public OrgSeasonTeamModelPagination GetOrgSeasonTeamModels(ref ReturnMessageModel model, OrgSeasonTeamGetInput inputmodel)
        {

            //var rl = _ppnStoredProcs.ExecSp(_orgGet, inputmodel);
            //model = rl.ToList<ReturnMessageModel>().FirstOrDefault();
            ////return rl.ToList<OrgSeasonTeamModel>();
            //return null;

            var rl = _ppnStoredProcs.ExecSp(_orgGet, inputmodel);
            model = rl.ToList<ReturnMessageModel>().FirstOrDefault();
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            var teamLicenseTeamDetails = rl.ToList<TeamLicenseTeamDetails>();
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgSeasonTeamModelPagination
            {
                SeasonTeamList = rl.ToList<OrgSeasonTeamModel>(),
                Pagination = paginationItm,
                TeamLicenseTeamDetails = teamLicenseTeamDetails[0]
            };
            return orgP;
        }

        public OrgLeagueStandingsTeamModelPagination GetOrgLeagueStandingsModels(ref ReturnMessageModel model, OrgLeagueStandingsGetInput inputmodel)
        {

            var rl = _ppnStoredProcs.ExecSp(_orgLeagueStandingsGet, inputmodel);
            model = rl.ToList<ReturnMessageModel>().FirstOrDefault();
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgLeagueStandingsTeamModelPagination
            {
                SeasonTeamStandingsList = rl.ToList<OrgLeagueStandingsTeamModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public LeagueSeasonTeamGameScoresPagination GetLeagueSeasonTeamGameScoresModel(LeagueSeasonTeamsGameScoresGetInput inputmodel)
        {

            var rl = _ppnStoredProcs.ExecSp(_leagueSeasonTeamGameScoresGet, inputmodel);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new LeagueSeasonTeamGameScoresPagination
            {
                SeasonTeamGameScoresDetails = rl.ToList<SeasonTeamGameScoresDetailsModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public SeasonTeamUniformInfo GetOrgSeasonTeamUniform(int seasonTeamId)
        {
            StoredProc _seasonTeamSp = new StoredProc("[sp.UniformDetailsOfTeam.Get]", typeof(UniformNameInfo), typeof(TotalUniform), typeof(SeasonTeamUniformDetails));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            var rl = _ppnStoredProcs.ExecSp(_seasonTeamSp, p);
            var output = new SeasonTeamUniformInfo();
            output.seasonTeamUniformDetails = rl.ToList<SeasonTeamUniformDetails>();
            output.uniformNameInfo = rl.ToList<UniformNameInfo>();
            output.totalUniform = rl.ToList<TotalUniform>().FirstOrDefault();
            return output;
        }

        public List<MySelectModel> GetOrgActiveSeasonTeams(int requestingUserId, int orgId, int? seasonId, bool showDistinctTeam)
        {
            StoredProc _seasonTeamSp = new StoredProc("[sp.OrgActiveSeasons.GetTeams]", typeof(MySelectModel));

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@SeasonId", seasonId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ShowDistinct", showDistinctTeam);
            var rl = _ppnStoredProcs.ExecSp(_seasonTeamSp, p);
            var orgSeasonTeamList = rl.ToList<MySelectModel>();

            return orgSeasonTeamList;

        }

        #region GetOrgSeasonTeamModelOld
        //public IList<OrgSeasonTeamModel> GetOrgSeasonTeamModels(ref ReturnMessageModel model, int requestingUserId, int seasonTeamId = 0, int seasonId = 0, int organizationId = 0, Int16 seasonYear = 0,
        //    int pageNumber = 1, int pageSize = 20, int showAll = 0, string rootUrl = "")
        //{
        //    var input = new OrgSeasonTeamGetInput
        //    {
        //        SeasonId = seasonId,
        //        RequestingUserId = requestingUserId,
        //        OrganizationId = organizationId,
        //        SeasonTeamId = seasonTeamId,
        //        SeasonYear = seasonYear,
        //        PageNumber = pageNumber,
        //        PageSize = pageSize,
        //        ShowAll = showAll,
        //        RootUrl = rootUrl
        //    };
        //    var rl = _ppnStoredProcs.ExecSp(_orgGet, input);
        //    model = rl.ToList<ReturnMessageModel>().FirstOrDefault();
        //    return rl.ToList<OrgSeasonTeamModel>();
        //    //var model = new User();
        //    //model.userlist = rl.ToList<User>[0];
        //    //return rl.ToList<OrganizationInfoModel>();

        //    //var rl = _ppnStoredProcs.ExecSp(_orgGet, input);
        //    //var paginationList = rl.ToList<Pagination>();
        //    //Pagination paginationItm = null;
        //    //if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

        //    //var orgP = new PlayerTrackerEligibility_Pagination
        //    //{
        //    //    // EligibleCriteria = rl.ToList<PlayerTrackerEligibleCriteria>(),
        //    //    Player = rl.ToList<PlayerTrackerEligibility>(),
        //    //    Pagination = paginationItm
        //    //};
        //    //return null;
        //}
        #endregion
        public void InsertOrgSeasonTeamBulk(ref OrgSeasonTeamBulkAdd orgseasonTeambulk)
        {
            try
            {
                _ppnStoredProcs.ExecSp(_orgSeasonTeamBulkAdd, orgseasonTeambulk);
            }
            catch (Exception)
            {
                orgseasonTeambulk.MsgType = "OK";
            }
        }
        public void InsertUpdateOrgSeasonTeam(ref OrgSeasonTeamUpdateInput orgseasonTeam)
        {
            _ppnStoredProcs.ExecSp(_orgSeasonTeamUpdate, orgseasonTeam);
        }
        public OrgSeasonTeamConfigurationModel GetSeasonTeamDetailsById(int seasonTeamId, int userId, string rootUrl = "")
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@UserId", userId);
            var rl = _ppnStoredProcs.ExecSp(_orgSeasonTeamConfiguration, p);
            var orgSeasonList = rl.ToList<OrgSeasonTeamModel>();
            var seasonTeam = (orgSeasonList.Count > 0) ? orgSeasonList[0] : null;
            var model = new OrgSeasonTeamConfigurationModel
            {
                MessageModel = rl.ToList<ReturnMessageModel>().FirstOrDefault(),
                OrgSeasonTeam = seasonTeam,
                OrgCoachConfigList = rl.ToList<OrgCoachConfigurationModel>(),
                OrgRosterPositionList = rl.ToList<OrgRosterPositionModel>(),
                OrgSeasonRosterPlayerList = rl.ToList<OrgSeasonRosterPlayerModel>(),
                OrgPlayerConfigList = rl.ToList<OrgPlayerConfigurationModel>(),
                OrgSportWisePositionList = rl.ToList<SportWisePositionModel>(),
                LineUpCardList = rl.ToList<LineUpCardModel>(),

            };
            return model;
        }

        public SeasonTeamInfo GetSeasonTeamInfoById(int seasonTeamId)
        {
            StoredProc spGetNotificeReceivers = new StoredProc("[sp.OrgSeasonTeam.GetById]", typeof(SeasonTeamInfo));
            var p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@SeasonTeamId", seasonTeamId);
            var rl = _ppnStoredProcs.ExecSp(spGetNotificeReceivers, p);
            return rl.ToList<SeasonTeamInfo>().FirstOrDefault();
        }

        public List<SeasonTeamCoach> GetSeasonTeamCoaches(int seasonTeamId, int requestingUserId)
        {
            StoredProc spGetTeamCoaches = new StoredProc("[sp.SeasonTeamCoach.Get]", typeof(SeasonTeamCoach));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(spGetTeamCoaches, p);
            return rl.ToList<SeasonTeamCoach>();
        }

        public List<SeasonTeamMember> GetSeasonTeamMembers(string seasonTeamIds)
        {
            var spSeasonTeamMember = new StoredProc("[sp.OrgSeasonTeamMember.GetShortList]", typeof(SeasonTeamMember));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@SeasonTeamIds", seasonTeamIds);
            var rl = _ppnStoredProcs.ExecSp(spSeasonTeamMember, p);
            var data = rl.ToList<SeasonTeamMember>();
            return data;
        }

        #endregion

        #region "Organization Coach Services"

        // Insert/Update Organization Coach
        public void InsertUpdateDeleteSeasonCoach(ref SeasonTeamCoachUpdateInput orgSeasonCoach)
        {
            _ppnStoredProcs.ExecSp(_orgSeasonCoachUpdate, orgSeasonCoach);
        }
        public void InsertUpdateSeasonTeamRoster(int userId, int createdBy, DateTime createdDate, int seasonTeamId, string rosterXml,
            ref string msgType, ref string msgText, string rosterStatusType, string lineUpCardXml, string defaultFormation = "")
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[10];
            p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p[1] = new SqlParameter("@RosterXml", rosterXml);
            p[2] = new SqlParameter("@LineUpCardXML", lineUpCardXml);

            p[3] = new SqlParameter("@UserId", userId);
            p[4] = new SqlParameter("@CreatedBy", createdBy);
            p[5] = new SqlParameter("@CreatedDate", createdDate);
            p[6] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10);
            p[7] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100);
            p[6].Direction = ParameterDirection.Output;
            p[7].Direction = ParameterDirection.Output;
            p[8] = new SqlParameter("@RosterStatusType", rosterStatusType);
            p[9] = new SqlParameter("@DefaultFormation", defaultFormation);
            _ppnStoredProcs.ExecSp(_orginsertUpdateSeasonTeamRoster, p);
            msgType = p[6].Value.ToString();
            msgText = p[7].Value.ToString();
        }

        public PlayerTrackerTeamModel GetCurrentSeasonTeams(int requestingUserId, int organizationId, string rootUrl = "")
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            //  p[1] = new SqlParameter("@CurDateTime", currentDateTime);
            // p[2] = new SqlParameter("@SportsId", sportsId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(_getGetCurrentSeasonTeamsSp, p);
            var orgP = new PlayerTrackerTeamModel
            {
                EligibleCriteria = rl.ToList<PlayerTrackerEligibleCriteria>(),
                Teams = rl.ToList<TeamModel>()
            };
            return orgP;
        }

        //public PlayerTrackerModel_Pagination GetPlayerTrackerBySeasonTeam(PlayerTrackerInputModel model)
        //{
        //    var rl = _ppnStoredProcs.ExecSp(_getPlayerTrackerBySeasonTeamSp, model);
        //    var paginationList = rl.ToList<Pagination>();
        //    Pagination paginationItm = null;
        //    if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

        //    var orgP = new PlayerTrackerModel_Pagination
        //    {
        //        PlayerTracker = rl.ToList<PlayerTrackerModel>(),
        //        Pagination = paginationItm
        //    };
        //    return orgP;
        //}

        public IList<TeamMemberModel> GetTeamMember(int teamId, int userId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@SeasonTeamId", teamId);
            p[1] = new SqlParameter("@RequestingUserId", userId);

            StoredProc _getTeamMemberModel = new StoredProc("[sp.TeamMember.Get]", typeof(TeamMemberModel));
            var data = _ppnStoredProcs.ExecSp(_getTeamMemberModel, p);
            return data.ToList<TeamMemberModel>();
        }

        public List<OrgEligibleCriteria> GetOrgEligibleCriteria(int requestingUserId, int organizationId)
        {
            var sp = new StoredProc("[sp.EligibilityCriteria.select]", typeof(OrgEligibleCriteria));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgEligibleCriteria>().ToList();
        }

        public PlayerTrackerPaginationModel PlayerTrackerGet(PlayerTrackerInputModel model)
        {
            var sp = new StoredProc<PlayerTrackerInputModel>(typeof(PlayerTrackerV2Model), typeof(Pagination)).HasName("[sp.PlayerTracker.Get]");

            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var orgP = new PlayerTrackerPaginationModel
            {
                PlayerTracker = rl.ToList<PlayerTrackerV2Model>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public void SavePlayerTracker(PlayerTrackerUpdateModel model, int userId, ref string msgType, ref string msgText)
        {

            var p = new SqlParameter[9];
            p[0] = new SqlParameter("@SeasonId", model.SeasonId);
            p[1] = new SqlParameter("@PlayerId", model.PlayerId);
            // p[2] = new SqlParameter("@UserStatusId", model.UserStatusId);
            p[2] = new SqlParameter("@MaxAgeGroupId", model.MaxAgeGroupId);
            p[3] = new SqlParameter("@EligibleTeam", model.EligibleTeamsXML);
            p[4] = new SqlParameter("@PreferredPosition", model.PreferredPositionsXML);
            p[5] = new SqlParameter("@HitterType", model.HitterTypesXML);
            p[6] = new SqlParameter("@RequestingUserId", userId);
            p[7] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[8] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_savePlayerTrackerSp, p);
            msgType = p[7].Value.ToString();
            msgText = p[8].Value.ToString();
        }

        public PlayerTrackerEligibility_Pagination GetPlayerTrackerEligibilitBySeasonTeam(PlayerTrackerEligibilityInputModel model)
        {
            var rl = _ppnStoredProcs.ExecSp(_getPlayerTrackerEligibilitySp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var orgP = new PlayerTrackerEligibility_Pagination
            {
                // EligibleCriteria = rl.ToList<PlayerTrackerEligibleCriteria>(),
                Player = rl.ToList<PlayerTrackerEligibility>(),
                Pagination = paginationItm
            };
            return orgP;
        }
        
        public void GetPlayerTrackerLookUpJson(int requestingUserId, ref string lookupJson, int seasonId = 0, int playerId = 0)
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@SeasonId", seasonId);
            p[1] = new SqlParameter("@PlayerId", playerId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            var sp = new StoredProc("[Sp.PlayerTracker.GetLookupJSON]");
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJson = p[3].Value.ToString();
        }

        public List<RosterApprovalModel> GetRosterApprovalList(int requestingUserId, int organizationId, string rootUrl = "")
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@SeasonTeam", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(_getRosterApprovalListSp, p);
            var list = new List<RosterApprovalModel>();
            var seasonteamIdlist = p[3].Value;
            if (seasonteamIdlist == null || seasonteamIdlist.ToString() == "")
                return list;
            var data = seasonteamIdlist.ToString().Split(',');
            foreach (var item in data)
            {
                var p1 = new SqlParameter[4];
                p1[0] = new SqlParameter("@SeasonTeamId", Convert.ToInt32(item));
                p1[1] = new SqlParameter("@RootURL", rootUrl);
                p1[2] = new SqlParameter("@UserId", requestingUserId);
                p1[3] = new SqlParameter("@OrderList", "APPROVE");
                var rl = _ppnStoredProcs.ExecSp(_getRosterApprovalListSpConfigurationSp, p1);
                var orgSeasonList = rl.ToList<OrgSeasonTeamModel>();
                var seasonTeam = (orgSeasonList.Count > 0) ? orgSeasonList[0] : null;
                var model = new RosterApprovalModel
                {
                    OrgSeasonTeam = seasonTeam,
                    OrgCoachConfigList = rl.ToList<OrgCoachConfigurationModel>(),
                    OrgRosterPositionList = rl.ToList<OrgRosterPositionModel>(),
                };
                list.Add(model);
            }

            return list;
        }
        //Get Game Roster Approval by sundar
        public List<GameRosterApprovalModel> GetGameRosterApprovalList(int requestingUserId, int organizationId, int seasonId, string rootUrl = "")
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@GameRosters", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@SeasonId", seasonId);
            _ppnStoredProcs.ExecSp(_getGameRosterApproval, p);
            var list = new List<GameRosterApprovalModel>();
            var rosterIdList = p[3].Value;
            if (rosterIdList == null || rosterIdList.ToString() == "")
                return list;

            foreach (var item in rosterIdList.ToString().Split(','))
            {
                var p1 = new SqlParameter[4];
                p1[0] = new SqlParameter("@GameRosterId", Convert.ToInt32(item));
                p1[1] = new SqlParameter("@RootURL", rootUrl);
                p1[2] = new SqlParameter("@UserId", requestingUserId);
                p1[3] = new SqlParameter("@OrderList", "APPROVE");

                StoredProc _getGameRosterApprovalListSp = new StoredProc("[sp.GameRoster.GetDetailsByID]",
                    typeof(ReturnMessageModel),
                    typeof(GameEventModel),
                    typeof(OrgGameCoachModel),
                    typeof(OrgGameRosterPlayersWithMultiPositions));

                var result = _ppnStoredProcs.ExecSp(_getGameRosterApprovalListSp, p1);

                //************** POPULATE EVENT, PLAYERS, COACHES BY GAMEROSTER START***************

                var model = new GameRosterApprovalModel
                {
                    OrgCoachConfigList = result.ToList<OrgGameCoachModel>(),
                    GameRosterPlayerMultiPositions = result.ToList<OrgGameRosterPlayersWithMultiPositions>(),
                    OrgGameEvent = result.ToList<GameEventModel>().FirstOrDefault()
                };

                //************** POPULATE EVENT, PLAYERS, COACHES BY GAMEROSTER END***************

                list.Add(model);
            }

            return list;
        }

        public void GameRosterApprovalUpdate(Int64 GameRosterId, int requestingUserId, string GameRosterStatus, string Note, ref string msgType, ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@GameRosterId", GameRosterId);
            p[1] = new SqlParameter("@RosterStatus", GameRosterStatus);
            p[2] = new SqlParameter("@Notes", Note);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10);
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100);
            p[4].Direction = ParameterDirection.Output;
            p[5].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(_gameRosterApprovalUpdateSp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }
        public List<RosterApprovalNotesModel> GetRosterApprovalNotesList(int requestingUserId, int seasonTeamId, string timezone = "")
        {
            var p1 = new SqlParameter[3];
            p1[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            p1[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p1[2] = new SqlParameter("@TimeZoneIdentifier", timezone);
            var rl = _ppnStoredProcs.ExecSp(_getRosterApprovalNotesListSp, p1);
            var data = rl.ToList<RosterApprovalNotesModel>();
            return data;
        }

        public List<GameRosterPlayerUserId> GetGameRosterPlayerUserIds(int gameRosterId, int requestingUserId)
        {
            var sp_gameRosterPlayerUserIds = new StoredProc("[sp.GameRosterPlayer.GetUserId]", typeof(GameRosterPlayerUserId));
            var p1 = new SqlParameter[2];
            p1[0] = new SqlParameter("@GameRosterId", gameRosterId);
            p1[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp_gameRosterPlayerUserIds, p1);
            var data = rl.ToList<GameRosterPlayerUserId>();
            return data;
        }

        public GameRosterGeneralInfo GetGameRosterGeneralInfo(int gameRosterId, int requestingUserId)
        {
            var sp_gameRosterGeneralInfo = new StoredProc("[sp.GameRoster.GetGeneralInfo]", typeof(GameRosterGeneralInfo));
            var p1 = new SqlParameter[2];
            p1[0] = new SqlParameter("@GameRosterId", gameRosterId);
            p1[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp_gameRosterGeneralInfo, p1);
            var data = rl.ToList<GameRosterGeneralInfo>().FirstOrDefault();
            return data;
        }

        public SeasonTeamPublicModel SeasonTeamGetPublic(SeasonTeamPublicGetInputModel model)
        {
            var sp = new StoredProc<SeasonTeamPublicGetInputModel>(typeof(SeasonTeamPublicModel)).HasName("[sp.SeasonTeam.GetPublic]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<SeasonTeamPublicModel>().FirstOrDefault();
        }

        public void TeamRosterApprovalUpdate(TeamRosterApprovalUpdateModel model, int requestingUserId, ref string msgType,
            ref string msgText)
        {
            if (msgType == null) throw new ArgumentNullException("msgType");
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@SeasonTeamId", model.SeasonTeamId);
            p[1] = new SqlParameter("@RosterStatus", model.RosterStatus);
            p[2] = new SqlParameter("@Notes", model.Notes);
            p[3] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10);
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 100);
            p[4].Direction = ParameterDirection.Output;
            p[5].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(_teamRosterApprovalUpdateSp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        #endregion

        #region Game Roster

        public OrgGameRosterConfigurationModel GetGameRosterDetails(int eventMetaId, int userId, string orderList, string rootUrl = "")
        {
            var orgGameRosterSp = new StoredProc("[sp.GameRoster.GetDetails]",
                typeof(ReturnMessageModel),
                typeof(GameEventModel),
                typeof(OrgGameCoachModel),
                typeof(OrgGameRosterPlayersWithMultiPositions),
                typeof(OrgGameRosterPositionModel),
                typeof(OrgGameRosterPlayerModel),
                typeof(OrgPlayerConfigurationModel),
                typeof(SportWisePositionModel),
                typeof(LineUpCardModel));

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@GameRosterId", eventMetaId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@UserId", userId);
            p[3] = new SqlParameter("@OrderList", orderList);
            var rl = _ppnStoredProcs.ExecSp(orgGameRosterSp, p);
            var orgSeasonList = rl.ToList<OrgSeasonTeamModel>();
            var seasonTeam = (orgSeasonList.Count > 0) ? orgSeasonList[0] : null;
            var model = new OrgGameRosterConfigurationModel
            {
                OrgPlayerConfigList = rl.ToList<OrgPlayerConfigurationModel>(),
                OrgCoachConfigList = rl.ToList<OrgGameCoachModel>(),
                OrgGameRosterPlayerList = rl.ToList<OrgGameRosterPlayerModel>(),
                OrgRosterPositionList = rl.ToList<OrgGameRosterPositionModel>(),
                OrgSportWisePositionList = rl.ToList<SportWisePositionModel>(),
                LineUpCardList = rl.ToList<LineUpCardModel>(),
                OrgGameEvent = rl.ToList<GameEventModel>().FirstOrDefault(),
                MessageModel = rl.ToList<ReturnMessageModel>().FirstOrDefault()
            };
            return model;
        }

        public List<LineUpCardModel> GetGameRosterLineUpCard(int eventMetaId, int userId, string rootUrl = "", bool isOfOpponentTeam = false)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@RequestingUserId", userId);
            p[1] = new SqlParameter("@RootURL", rootUrl);
            p[2] = new SqlParameter("@GameRosterId", eventMetaId);
            p[3] = new SqlParameter("@IsOfOpponentTeam", isOfOpponentTeam);

            var sp = new StoredProc("[sp.GameLineUpCard.Get]", typeof(LineUpCardModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<LineUpCardModel>();

        }

        public void GameRosterUpdate(GameRosterUpdateInputModel model, ref string msgType, ref string msgText)
        {
            if (model.MsgType == null) throw new ArgumentNullException("msgType");
            if (model.MsgText == null) throw new ArgumentNullException("msgText");

            var _gameRosterInsertBulkSp = new StoredProc<GameRosterUpdateInputModel>().HasName("[sp.GameRoster.InsertBulk]");
            var rl = _ppnStoredProcs.ExecSp(_gameRosterInsertBulkSp, model);

            msgType = model.MsgType;
            msgText = model.MsgText;
        }

        public void GameRosterCoachUpdate(ref GameRosterCoachInputUpdateModel gameRosterCoach)
        {
            var _gameRosterCoachUpdate = new StoredProc<GameRosterCoachInputUpdateModel>().HasName("[sp.GameRosterCoach.Update]");
            _ppnStoredProcs.ExecSp(_gameRosterCoachUpdate, gameRosterCoach);
        }

        public OrgGameCoach GetOrgCoachesForGameRoster(CoachListFilterModel model)
        {
            var p = new SqlParameter[12];
            p[0] = new SqlParameter("@CoachUserId", null);
            p[1] = new SqlParameter("@CoachId", null);
            p[2] = new SqlParameter("@GameRosterId", model.GameRosterId);
            p[3] = new SqlParameter("@SportsId", 1);
            p[4] = new SqlParameter("@FilterGameRoster", model.FilterGameRoster);
            p[5] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[6] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[7] = new SqlParameter("@RootURL", model.RootURL);
            p[8] = new SqlParameter("@PageNumber", 1);
            p[9] = new SqlParameter("@ShowDeleted", 0);
            p[10] = new SqlParameter("@PageSize", 20);
            p[11] = new SqlParameter("@ShowAll", 1);

            var _gameCoachListSp = new StoredProc("[sp.GameRosterCoachList.Get]",
                typeof(OrganizationCoachModel),
                typeof(Pagination),
                typeof(CoachWiseSpeciality)
            );
            var rl = _ppnStoredProcs.ExecSp(_gameCoachListSp, p);
            var returnModel = new OrgGameCoach
            {
                CoachInfo = rl.ToList<OrganizationCoachModel>(),
                Pagination = rl.ToList<Pagination>().FirstOrDefault()
            };
            return returnModel;
        }

        public List<GameRosterCoach> GetGameRosterCoaches(int gameRosterId, int requestingUserId)
        {
            var sp_gameRosterCoaches = new StoredProc("[sp.GameRosterCoach.GetUserIdEmail]", typeof(GameRosterCoach));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@GameRosterId", gameRosterId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp_gameRosterCoaches, p);
            var data = rl.ToList<GameRosterCoach>();
            return data;
        }
        
        #endregion

    }
}
