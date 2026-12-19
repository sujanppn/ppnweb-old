using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Organization;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Contract;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IOrganizationInfoService : IService<OrganizationInfo>
    {
        IList<OrganizationInfoModel> GetOrgInfo(OrgInfoGetInput input);
        IList<OrganizationInfoModel> GetMyHierarchicalOrgInfo(int userId, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 1);
        IList<MySelectModel> GetOrganizationsSelectList(int userId, int parentOrganizationId = 0, int currentOrganizationId = 0);
        OrgCoach_Pagination GetOrgCoachInfo(int userId = 0, int organizationId = 0, int coachId = 0, int seasonTeamId = 0, int sportsId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, int filterseasonteam = 0, string rootURL = "");
        OrgCoachNotes_Pagination GetOrgCoachNotes(int userId, int coachId, int pageNumber = 1, int pageSize = 20, int showAll = 0, string timezone = "");
        OrgCoach_Speciality GetOrgCoachInfoById(int coachId);
        OrgCoachDetails_Pagination GetOrganizationCoaches(int userId = 0, int organizationId = 0, bool showTerminatedCoaches = false, int coachId = 0, int sportsId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string sortField = "", string sortOrder = "", bool showImage = false, string rootURL = "", string searchTxt = "");
        List<OrgAdminCoachDetailsWithCC> GetAdminCoachWhoHaveCC(int userId = 0, int orgId = 0);
        CoachAssignedTeam_Pagination GetCoachAssignedTeamById(int userId = 0, int coachId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string sortField = "", string sortOrder = "", string rootURL = "");
        void UpdateOrgInfo(ref OrganizationInfoUpdateModel org);

        List<PPNPackage> GetPPNPackage(int? requestingUserId);
        void UpdateOrgInvitation(ref OrgInvitationUpdateModel orginvitation);
        List<MySelectModel> GetOrganizationSeasonTeamSelectModel(int organizationId, int year);
        List<MySelectModelWithChecked> GetOrganizationListModelSelectModelByUserId(int userId);
        List<ContactInfoOfParentOrg> GetParentOrgContactInfo(int userId, int orgId);
        void OrgAllowEditPlayerProfileUpdate(ref OrgAllowEditPlayerProfileInput model);
        void OrgCoachAllowEditPlayerProfileUpdate(ref OrgCoachAllowEditPlayerProfileInput model);
        List<OrgLocation> GetOrganizationAddressList(int userId);
        void GetOrgCoachLookupJson(ref string lookupJson, int organizationId = 0, int sportsId = 0, int coachId = 0, string lookupFor = "ALL");
        void GetOrgCoachTitleLookupJson(ref string lookupJson, int organizationId = 0, int sportsId = 0, int coachId = 0, string lookupFor = "ALL");
        void OrganizationCoachUpdateByDetails(OrganizationCoachUpdateModel model, int userId, int createdBy, DateTime createdDate, ref string msgType, ref string msgText);
        void GetOrgSeasonTeamLookupJson(ref string lookupJson, int orgId = 0, int sportsId = 0, string lookupFor = "ALL");
        void OrgSeasonTeamCopy(ref OrgSeasonTeamCopyInputModel model);
        List<OrgSeasonSelectModel> GetOrgSeasonsBySeasonState(int organizationId, int requestingUserId, string seasonState);
        List<OrgContractTypeModel> GetOrgContractType(int organizationId, int requestingUserId, bool activeOnly);
        List<OrgContractTypeWithUsageModel> GetOrgContractTypeWithUsage(int organizationId, int requestingUserId, int contractingUserId, bool activeOnly);
        OrgContractTypeModel GetOrgContractTypeDetail(int id, int requestingUserId, ref string msgType, ref string msgText);
        List<OrgSeasonTeamSelectModel> GetOrgSeasonTeamSelect(OrgSeasonTeamSelectInputModel model);
        void SavePlayingCategory(ref PlayingCategoryModel model);
        void SaveOrgSeason(ref OrgSeasonUpdateInput model);
        void SaveOrgContractType(ref OrgContractTypeUpdateInput model);
        void AssignTeamLicenseToCoach(ref AssignTeamLiceseToCoachInputModel model);

        //Organization Sponsor Update 
        void OrganizationSponsorUpdate(ref OrgSponsorUpdateInput input);
        void GetCoachRoleListJson(ref string lookupJson, int userId);
        OrgUserModel GetOrgCoachByInviteId(string inviteGuid);
        GetMobileAppUpdates_Pagination GetMobileAppUpdates(int pageNumber = 1, int pageSize = 20, int showAll = 1);
        AssignedTeamCoachGeneralInfo GetAssignedTeamCoach(int teamCoachId);
        Dictionary<int, string> GetAllOrganizationDdl();
        List<MySelectModel> GetOrgParentables(int orgId);
        List<MySelectModel> GetAdminCoachOrganization(int orgId, int requestingUserId);
        void MoveCoachToOrganization(ref OrganizationCoachMoveModel model);
        List<PlayerOrganizationModel> PlayerOrganizationList(int userId, string rootUrl="");
        CheckPlayerProfileEditPermissionOutputModel CheckPlayerProfileEditPermission(int playerUserId, int orgId, int reqUserId);
        List<GetCoachListofOrg> GetCoachListofOrg(int userId,int orgId);
        List<GetDetailsToSendPushNotificationModel> GetDetailsToSendPushNotification(string code);
        List<GetDetailsToSendPushNotificationModel> GetDetailsToSendNewAppPushNotification(string code, int appVersion, string smartphonePlatform);
        void UpdateSendSystemPushNotificationStatus(int notificationId);
        List<OrgWithLeagueManagementModel> GetOrganizationsWithLeagueManagement();
        List<OrgSeasonSelectPublicModel> GetOrgSeasonsPublic(string organizationCode, string seasonState);
    }

    public class OrganizationInfoService : Service<OrganizationInfo>, IOrganizationInfoService
    {
        private readonly IRepository<OrganizationInfo> _repository;
        private readonly IAddressService _addressService;
        private readonly PPNContextSp _ppnStoredProcs;

       ////Get Coach Info
        private readonly StoredProc<OrgCoachGetInput> _orgCoachGet = new StoredProc<OrgCoachGetInput>(typeof(OrganizationCoachModel), typeof(Pagination), typeof(CoachWiseSpeciality)).HasName("[sp.OrgCoach.Get]");
        //Get Coach Details Info
        private readonly StoredProc<OrgCoachDetailsGetInput> _orgCoachDetailsGet = new StoredProc<OrgCoachDetailsGetInput>(typeof(OrganizationCoachDetailsModel), typeof(Pagination)).HasName("[sp.OrgCoach.GetByDetails]");
        //
        private readonly StoredProc _orgCoachAssignedTeam = new StoredProc("[sp.CoachAssignedTeam]", typeof(CoachAssignedTeamModel), typeof(Pagination));
        //Get Coach Notes
        private readonly StoredProc _orgCoachNotesSp = new StoredProc("[sp.CoachNotes.Get]", typeof(CoachNotesModel), typeof(Pagination));
        ////Get Organization Players
        //Update Org Invitation
        private readonly StoredProc<OrgInvitationUpdateModel> _updateOrgInvitation = new StoredProc<OrgInvitationUpdateModel>().HasName("[sp.OrgInvitation.UpdateUserInfo]");

        private readonly StoredProc _getOrgCoachByInvitationId = new StoredProc("[sp.OrgCoach.GetByInviteId]", typeof(OrgUserModel));
        //Get Organization SeasonTeamSelectModel
        private readonly StoredProc _orgSeasonTeamSelectModel = new StoredProc("[sp.SeasonTeam.GetByOrganizationAndYear]", typeof(MySelectModel));

        private readonly StoredProc _organizationAddressList = new StoredProc("[sp.Organization.GetByUserIdAddressList]", typeof(OrgLocation));
        //Get Lookup JSON For Organization Coaches
        private readonly StoredProc _orgCoachLookupJson = new StoredProc("[sp.OrgCoach.GetLookupJSON]");

        //update organization Coach Update By Details
        private readonly StoredProc _organizationCoachUpdateByDetailsSp = new StoredProc("[sp.OrganizationCoach.UpdateByDetails]");
        // update organization Spondor
        private readonly StoredProc<OrgSponsorUpdateInput> _orgSponsorUpdate = new StoredProc<OrgSponsorUpdateInput>().HasName("[sp.OrgSponsor.Update]");
        private readonly StoredProc _orgCoachLookupJsonSp = new StoredProc("[sp.CoachRoleList.GetJSON]");

        public OrganizationInfoService(IRepositoryAsync<OrganizationInfo> repository, IAddressService addressService)
            : base(repository)
        {
            _repository = repository;
            _addressService = addressService;
            _ppnStoredProcs = new PPNContextSp();
        }
        //Get Organization Info
        public IList<OrganizationInfoModel> GetOrgInfo(OrgInfoGetInput input)
        {
            // Get Organization Info
            var sp = new StoredProc<OrgInfoGetInput>(typeof(OrganizationInfoModel), typeof(Pagination)).HasName("[sp.OrganizationInfo.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrganizationInfoModel>();
        }

        public IList<OrganizationInfoModel> GetMyHierarchicalOrgInfo(int userId, int organizationId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 1)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@PageNumber", pageNumber);
            p[2] = new SqlParameter("@PageSize", pageSize);
            p[3] = new SqlParameter("@ShowAll", showAll);
            p[4] = new SqlParameter("@ParentOrganizationId", organizationId);
            var sp = new StoredProc("[sp.UserHierarchialOrganizations.Get]", typeof(OrganizationInfoModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrganizationInfoModel>();
        }

        public IList<MySelectModel> GetOrganizationsSelectList(int userId, int parentOrganizationId = 0, int currentOrganizationId = 0)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@ParentOrganizationId", parentOrganizationId);
            p[2] = new SqlParameter("@CurrentOrganizationId", currentOrganizationId);
            var sp = new StoredProc("[sp.UserHierarchialOrganizationsSelect.Get]", typeof(MySelectModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MySelectModel>();
        }
        // Coach Assigned Team
        public CoachAssignedTeam_Pagination GetCoachAssignedTeamById(int userId = 0, int coachId = 0, int pageNumber = 1,
            int pageSize = 20, int showAll = 0, string sortField = "", string sortOrder = "", string rootURL = "")
        {
            var p = new SqlParameter[8];
            p[0] = new SqlParameter("@CoachId", coachId);
            p[1] = new SqlParameter("@RootURL", rootURL);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            p[3] = new SqlParameter("@PageNumber", pageNumber);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowAll", showAll);
            p[6] = new SqlParameter("@Field", sortField);
            p[7] = new SqlParameter("@Direction", sortOrder);
            var rl = _ppnStoredProcs.ExecSp(_orgCoachAssignedTeam, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new CoachAssignedTeam_Pagination
            {
                CoachAssignedTeams = rl.ToList<CoachAssignedTeamModel>(),
                pagination = paginationItm
            };
            return orgP;
        }
        public void UpdateOrgInfo(ref OrganizationInfoUpdateModel org)
        {
            //Update Organization Info
            var orgUpdate = new StoredProc<OrganizationInfoUpdateModel>().HasName("[sp.OrganizationInfo.Update]");
            _ppnStoredProcs.ExecSp(orgUpdate, org);
        }

        public List<PPNPackage> GetPPNPackage(int? requestingUserId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RequestingUserId",  requestingUserId);
            var sp = new StoredProc("[sp.PPNPackage.Get]", typeof(PPNPackage));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PPNPackage>().ToList();
        }

        public void UpdateOrgInvitation(ref OrgInvitationUpdateModel orginvitation)
        {
            _ppnStoredProcs.ExecSp(_updateOrgInvitation, orginvitation);
        }
        //Get Coach Info Model
        public OrgCoach_Pagination GetOrgCoachInfo(int userId = 0, int organizationId = 0, int coachId = 0, int seasonTeamId = 0, int sportsId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, int filterseasonteam = 0, string rootURL = "")
        {
            var input = new OrgCoachGetInput
            {
                CoachUserId = userId,
                CoachId = coachId,
                OrganizationId = organizationId,
                SportsId = sportsId,
                SeasonTeamId = seasonTeamId,
                filterseasonteam = filterseasonteam,
                PageNumber = pageNumber,
                PageSize = pageSize,
                ShowAll = showAll,
                RootURL = rootURL
            };
            var rl = _ppnStoredProcs.ExecSp<OrgCoachGetInput>(_orgCoachGet, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgCoach_Pagination
            {
                OrganizationCoaches = rl.ToList<OrganizationCoachModel>(),
                pagination = paginationItm
            };
            return orgP;
        }

        public OrgCoachNotes_Pagination GetOrgCoachNotes(int userId, int coachId, int pageNumber = 1, int pageSize = 20, int showAll = 0, string timezone = "")
        {
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@RequestingUserId", userId);
            p[1] = new SqlParameter("@CoachId", coachId);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@PageSize", pageSize);
            p[4] = new SqlParameter("@ShowAll", showAll);
            p[5] = new SqlParameter("@TimeZoneIdentifier", timezone);
            var rl = _ppnStoredProcs.ExecSp(_orgCoachNotesSp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgCoachNotes_Pagination
            {
                Notes = rl.ToList<CoachNotesModel>(),
                pagination = paginationItm
            };
            return data;
        }
        //Get Coach Info With Details
        public OrgCoachDetails_Pagination GetOrganizationCoaches(int userId = 0, int organizationId = 0, bool showTerminatedCoaches = false, int coachId = 0, int sportsId = 0, int pageNumber = 1, int pageSize = 20, int showAll = 0, string sortField = "", string sortOrder = "", bool showImage = false, string rootURL = "", string searchTxt = "")
        {
            var p = new SqlParameter[13];
            p[0] = new SqlParameter("@CoachUserId", 0);
            p[1] = new SqlParameter("@CoachId", coachId);
            p[2] = new SqlParameter("@OrganizationId", organizationId);
            p[3] = new SqlParameter("@SportsId", sportsId);
            p[4] = new SqlParameter("@PageNumber", pageNumber);
            p[5] = new SqlParameter("@PageSize", pageSize);
            p[6] = new SqlParameter("@ShowAll", showAll);
            p[7] = new SqlParameter("@Field", sortField);
            p[8] = new SqlParameter("@Direction", sortOrder);
            p[9] = new SqlParameter("@RootURL", rootURL);
            p[10] = new SqlParameter("@RequestingUserId", userId);
            p[11] = new SqlParameter("@SearchText", searchTxt);
            p[12] = new SqlParameter("@ShowTerminatedCoaches", showTerminatedCoaches);
            var rl = _ppnStoredProcs.ExecSp(_orgCoachDetailsGet, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new OrgCoachDetails_Pagination
            {
                OrganizationCoaches = rl.ToList<OrganizationCoachDetailsModel>(),
                pagination = paginationItm
            };
            return orgP;
        }

        //Get Coach Info With Details
        public List<OrgAdminCoachDetailsWithCC> GetAdminCoachWhoHaveCC(int userId = 0, int orgId = 0)
        {
            var sp = new StoredProc("[sp.GetAdminCoachWhoHaveCC]", typeof(OrgAdminCoachDetailsWithCC));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            var data = _ppnStoredProcs.ExecSp(sp, p);
            return data.ToList<OrgAdminCoachDetailsWithCC>();
        }

        //Get Organizations with League Management Package
        public List<OrgWithLeagueManagementModel> GetOrganizationsWithLeagueManagement()
        {
            var sp = new StoredProc("[sp.GetOrganizationsWithLeagueManagement]", typeof(OrgWithLeagueManagementModel));
            var data = _ppnStoredProcs.ExecSp(sp);
            return data.ToList<OrgWithLeagueManagementModel>();
        }

        //Get Coach Info Model By ID
        public OrgCoach_Speciality GetOrgCoachInfoById(int coachId)
        {
            var input = new OrgCoachGetInput
            {
                CoachUserId = 0,
                CoachId = coachId,
                OrganizationId = 0,
                SportsId = 0,
                SeasonTeamId = 0,
                PageNumber = 1,
                PageSize = 1,
                ShowAll = 1
            };
            var rl = _ppnStoredProcs.ExecSp(_orgCoachGet, input);

            var coachList = rl.ToList<OrganizationCoachModel>();
            OrganizationCoachModel model = null;
            if (coachList.Any()) { model = coachList[0]; }
            var orgCoach = new OrgCoach_Speciality
            {
                CoachSpeciality = rl.ToList<CoachWiseSpeciality>(),
                CoachInfo = model
            };
            return orgCoach;
        }

        public List<MySelectModel> GetOrganizationSeasonTeamSelectModel(int organizationId, int year)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@Year", year);
            p[2] = new SqlParameter("@ShowDeleted", 0);
            var data = _ppnStoredProcs.ExecSp(_orgSeasonTeamSelectModel, p);
            return data.ToList<MySelectModel>();
        }

        public List<MySelectModelWithChecked> GetOrganizationListModelSelectModelByUserId(int userId)
        {
            var sp = new StoredProc("[sp.Organization.GetByUserId]", typeof(MySelectModelWithChecked));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var data = _ppnStoredProcs.ExecSp(sp, p);
            return data.ToList<MySelectModelWithChecked>();
        }

        public List<ContactInfoOfParentOrg> GetParentOrgContactInfo(int userId, int orgId)
        {
            var sp = new StoredProc("[sp.GetParentOrgContactInfo.GetByUserId]", typeof(ContactInfoOfParentOrg));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@OrgId", orgId);
            var data = _ppnStoredProcs.ExecSp(sp, p);
            return data.ToList<ContactInfoOfParentOrg>();
        }

        public void OrgAllowEditPlayerProfileUpdate(ref OrgAllowEditPlayerProfileInput model)
        {
            var sp = new StoredProc<OrgAllowEditPlayerProfileInput>().HasName("[sp.OrgPlayer.AllowProfileEdit.UpdateBulk]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgCoachAllowEditPlayerProfileUpdate(ref OrgCoachAllowEditPlayerProfileInput model)
        {
            var sp = new StoredProc<OrgCoachAllowEditPlayerProfileInput>().HasName("[sp.OrgCoach.AllowProfileEdit.UpdateBulk]");
            _ppnStoredProcs.ExecSp(sp, model);
        }


        public List<OrgLocation> GetOrganizationAddressList(int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var data = _ppnStoredProcs.ExecSp(_organizationAddressList, p);
            return data.ToList<OrgLocation>();
        }


        public List<OrganizationInfo> Demo()
        {
            var data2 = _addressService.Queryable().ToList();
            var temp2 = data2;
            var data = _repository.Queryable().ToList();
            return data;
        }
        // Get Organization Coach Lookup JSON values
        public void GetOrgCoachLookupJson(ref string lookupJson, int organizationId = 0, int sportsId = 0, int coachId = 0, string lookupFor = "ALL")
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@CoachId", coachId);
            p[3] = new SqlParameter("@LookupForCSV", lookupFor);
            p[4] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(_orgCoachLookupJson, p);
            lookupJson = p[4].Value.ToString();
        }

        // Get Organization Coach Lookup JSON values
        public void GetOrgCoachTitleLookupJson(ref string lookupJson, int organizationId = 0, int sportsId = 0, int coachId = 0, string lookupFor = "ALL")
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@CoachId", coachId);
            p[3] = new SqlParameter("@LookupForCSV", lookupFor);
            p[4] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(new StoredProc("[sp.OrgCoach.GetCoachTitleJSON]"), p);
            lookupJson = p[4].Value.ToString();
        }

        public void OrganizationCoachUpdateByDetails(OrganizationCoachUpdateModel model, int userId, int createdBy, DateTime createdDate, ref string msgType, ref string msgText)
        {
            var p = new SqlParameter[15];
            p[0] = new SqlParameter("@CoachId", model.CoachId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@CreatedBy", createdBy);
            p[3] = new SqlParameter("@CreatedDate", createdDate);
            p[4] = new SqlParameter("@OrgCoachTitleXML", model.OrgCoachTitleXML);
            p[5] = new SqlParameter("@CoachRoleId", model.UserRoleId);
            p[6] = new SqlParameter("@PlayingCategoryXML", model.PlayingCategoryXML);
            p[7] = new SqlParameter("@AvailableId", model.AvailableId);
            p[8] = new SqlParameter("@SpecialityXML", model.SpecialityXML);
            p[9] = new SqlParameter("@CoachNote", model.Notes);
            p[10] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[11] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[12] = new SqlParameter("@ContractStatusId", model.ContractStatusId);

            p[13] = new SqlParameter("@UserStatusId", model.UserStatusId);
            p[14] = new SqlParameter("@DontSendEmail", model.DontSendEmail);
            _ppnStoredProcs.ExecSp(_organizationCoachUpdateByDetailsSp, p);
            msgType = p[10].Value.ToString();
            msgText = p[11].Value.ToString();

        }

        public void GetOrgSeasonTeamLookupJson(ref string lookupJson, int orgId = 0, int sportsId = 0, string lookupFor = "ALL")
        {
            var p = new SqlParameter[4];

            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@LookupForCSV", lookupFor);
            p[3] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            var sp = new StoredProc("[sp.SeasonTeamLookup.GetJSON]");//new StoredProc("[sp.SeasonTeam.GetLookupJSON]");
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJson = p[3].Value.ToString();
        }
        public void OrgSeasonTeamCopy(ref OrgSeasonTeamCopyInputModel model)
        {
            var sp = new StoredProc<OrgSeasonTeamCopyInputModel>().HasName("[sp.SeasonTeam.CopyNew]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<OrgContractTypeModel> GetOrgContractType(int organizationId, int requestingUserId, bool activeOnly)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrgId", organizationId);
            p[1] = new SqlParameter("@IsActive", activeOnly);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ShowAll", 1);
            var sp = new StoredProc("[sp.OrgContractType.Get]", typeof(OrgContractTypeModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgContractTypeModel>().ToList();
        }

        public List<OrgContractTypeWithUsageModel> GetOrgContractTypeWithUsage(int organizationId, int requestingUserId, int contractingUserId, bool activeOnly)
        {
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrgId", organizationId);
            p[1] = new SqlParameter("@IsActive", activeOnly);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ShowAll", 1);
            p[4] = new SqlParameter("@UserId", contractingUserId);
            var sp = new StoredProc("[sp.OrgContractType.GetForPlayer]", typeof(OrgContractTypeWithUsageModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgContractTypeWithUsageModel>().ToList();
        }

        public OrgContractTypeModel GetOrgContractTypeDetail(int id, int requestingUserId, ref string msgType, ref string msgText)
        {
            if (msgText == null) throw new ArgumentNullException("msgText");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@ContractTypeId", id);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var sp = new StoredProc<OrgContractTypeModel>(typeof(OrgContractTypeModel)).HasName("[sp.OrgContractTypeDetail.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            return rl.ToList<OrgContractTypeModel>().FirstOrDefault();
        }

        public List<OrgSeasonSelectModel> GetOrgSeasonsBySeasonState(int organizationId, int requestingUserId, string seasonState)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SeasonState", seasonState);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@ShowAll", 1);
            var sp = new StoredProc("[sp.OrgSeason.Select]", typeof(OrgSeasonSelectModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgSeasonSelectModel>().ToList();
        }

        public List<OrgSeasonSelectPublicModel> GetOrgSeasonsPublic(string organizationCode, string seasonState)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationCode", organizationCode);
            p[1] = new SqlParameter("@SeasonState", seasonState);
            p[2] = new SqlParameter("@ShowAll", 1);
            var sp = new StoredProc("[sp.GetOrgSeasonsPublic]", typeof(OrgSeasonSelectPublicModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgSeasonSelectPublicModel>().ToList();
        }

        public OrgSeasonSelectPagination GetOrgSeasonsPaginationBySeasonState(int organizationId, int requestingUserId,
            string seasonState, int pageNumber = 1, int pageSize = 10, int showAll = 0)
        {
            var p = new SqlParameter[6];

            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SeasonState", seasonState);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@PageNumber", pageNumber);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowAll", showAll);
            var sp = new StoredProc("[sp.OrgSeason.Select]", typeof(OrgSeasonSelectModel), typeof(Pagination));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new OrgSeasonSelectPagination { Seasons = rl.ToList<OrgSeasonSelectModel>(), Pagination = paginationItem };
            return result;
        }

        public List<OrgSeasonTeamSelectModel> GetOrgSeasonTeamSelect(OrgSeasonTeamSelectInputModel model)
        {
            var sp = new StoredProc<OrgSeasonTeamSelectInputModel>(typeof(OrgSeasonTeamSelectModel)).HasName("[sp.SeasonTeams.Select]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<OrgSeasonTeamSelectModel>().ToList();
        }

        public List<PlayerOrganizationModel> PlayerOrganizationList(int userId, string rootUrl="")
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@RootUrl", rootUrl);
            var sp = new StoredProc("[sp.PlayerOrganization.List]", typeof(PlayerOrganizationModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PlayerOrganizationModel>();
        }

        public OrgSeasonTeamSelectPagination GetOrgSeasonTeamSelectPagination(OrgSeasonTeamSelectInputModel model)
        {
            var sp = new StoredProc<OrgSeasonTeamSelectInputModel>(typeof(OrgSeasonTeamSelectModel), typeof(Pagination)).HasName("[sp.SeasonTeams.Select]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItem = null;
            if (paginationList.Count > 0) { paginationItem = paginationList[0]; }
            var result = new OrgSeasonTeamSelectPagination { Teams = rl.ToList<OrgSeasonTeamSelectModel>(), Pagination = paginationItem };
            return result;
        }

        public void SavePlayingCategory(ref PlayingCategoryModel model)
        {
            var p = new SqlParameter[18];

            p[0] = new SqlParameter("@ActionType", model.ActionType);
            p[1] = new SqlParameter("@PlayingCategoryId", model.PlayingCategoryId);
            p[2] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[3] = new SqlParameter("@SportsId", model.SportsId);
            p[4] = new SqlParameter("@AgeGroupId", model.AgeGroupId);
            p[5] = new SqlParameter("@TeamSkillLevelId", model.TeamSkillLevelId);
            p[6] = new SqlParameter("@PlayingCategoryName", model.PlayingCategoryName);
            p[7] = new SqlParameter("@MaxRosterSize", model.MaxRosterSize);
            p[8] = new SqlParameter("@MinRosterSize", model.MinRosterSize);
            p[9] = new SqlParameter("@IsActive", model.IsActive);
            p[10] = new SqlParameter("@CreatedBy", model.CreatedBy);
            p[11] = new SqlParameter("@CreatedDate", model.CreatedDate);
            p[12] = new SqlParameter("@UpdatedBy", model.UpdatedBy);
            p[13] = new SqlParameter("@UpdatedDate", model.UpdatedDate);
            p[12] = new SqlParameter("@DeletedBy", model.DeletedBy);
            p[13] = new SqlParameter("@DeletedDate", model.DeletedDate);
            p[14] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[15] = new SqlParameter("@ReturnPrimaryID", SqlDbType.Int)
            {
                Direction = ParameterDirection.Output
            };
            p[16] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[17] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };


            var playingCategorySp = new StoredProc("[sp.PlayingCategory.Update]");

            _ppnStoredProcs.ExecSp(playingCategorySp, p);
            model.ReturnPrimaryID = Convert.ToInt32(p[15].Value);
            model.MsgType = p[16].Value.ToString();
            model.MsgText = p[17].Value.ToString();
        }

        public void SaveOrgSeason(ref OrgSeasonUpdateInput model)
        {
            var sp = new StoredProc<OrgSeasonUpdateInput>().HasName("[sp.OrgSeason.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void SaveOrgContractType(ref OrgContractTypeUpdateInput model)
        {
            var sp = new StoredProc<OrgContractTypeUpdateInput>().HasName("[sp.OrgContractType.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void AssignTeamLicenseToCoach(ref AssignTeamLiceseToCoachInputModel model)
        {
            var sp = new StoredProc<AssignTeamLiceseToCoachInputModel>().HasName("[sp.AssignTeamLicenseToCoach.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrganizationSponsorUpdate(ref OrgSponsorUpdateInput input)
        {
            _ppnStoredProcs.ExecSp(_orgSponsorUpdate, input);
        }

        public void GetCoachRoleListJson(ref string lookupJson, int userId)
        {
            if (lookupJson == null) throw new ArgumentNullException("lookupJson");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 800000);
            p[1].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(_orgCoachLookupJsonSp,240,p);
            lookupJson = p[1].Value.ToString();
        }

        public OrgUserModel GetOrgCoachByInviteId(string inviteGuid)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@InvitationGuid", inviteGuid);
            var rl = _ppnStoredProcs.ExecSp(_getOrgCoachByInvitationId, p);
            return rl.ToList<OrgUserModel>().FirstOrDefault();
        }

        public AssignedTeamCoachGeneralInfo GetAssignedTeamCoach(int coachId, string coachTitle, int seasonTeamId)
        {
            StoredProc _getAssignedCoachInfo = new StoredProc("[sp.SeasonTeamCoach.GetGeneralInfo]", typeof(AssignedTeamCoachGeneralInfo));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@CoachId", coachId);
            p[1] = new SqlParameter("@CoachTitle", coachTitle);
            p[2] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            var rl = _ppnStoredProcs.ExecSp(_getAssignedCoachInfo, p);
            return rl.ToList<AssignedTeamCoachGeneralInfo>().FirstOrDefault();
        }

        public AssignedTeamCoachGeneralInfo GetAssignedTeamCoach(int teamCoachId)
        {
            StoredProc _getAssignedCoachInfoById = new StoredProc("[sp.SeasonTeamCoach.GetInfoById]", typeof(AssignedTeamCoachGeneralInfo));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@TeamCoachId", teamCoachId);
            var rl = _ppnStoredProcs.ExecSp(_getAssignedCoachInfoById, p);
            return rl.ToList<AssignedTeamCoachGeneralInfo>().FirstOrDefault();
        }

        public Dictionary<int, string> GetAllOrganizationDdl()
        {
            var query = this.Query(x => x.DeletedDate == null && x.IsActive).Select(x => new { OrgId = x.OrganizationId, OrgName = x.OrganizationName }).OrderBy(x => x.OrgName).ToDictionary(x => x.OrgId, y => y.OrgName);
            return query;
        }

        public List<MySelectModel> GetOrgParentables(int orgId)
        {
            var sp = new StoredProc("[sp.OrganizationInfo.GetParentables]", typeof(MySelectModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MySelectModel>();
        }

        public List<MySelectModel> GetAdminCoachOrganization(int orgId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.AdminCoachOrganization.get]", typeof(MySelectModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@OrganizationId", orgId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MySelectModel>();
        }

        public void MoveCoachToOrganization(ref OrganizationCoachMoveModel model)
        {
            var sp = new StoredProc("[sp.OrgCoach.Move]");
            var p = new SqlParameter[6];

            p[0] = new SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[1] = new SqlParameter("@FromOrgId", model.FromOrgId);
            p[2] = new SqlParameter("@ToOrgId", model.ToOrgId);
            p[3] = new SqlParameter("@UserIds", string.Join(",", model.UserIds));
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 20)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(sp, p);

            model.MsgType = p[4].Value.ToString();
            model.MsgText = p[5].Value.ToString();
        }

        public CheckPlayerProfileEditPermissionOutputModel CheckPlayerProfileEditPermission(int playerUserId, int orgId, int reqUserId)
        {
            var sp = new StoredProc("[sp.CheckPlayerProfileEditPermission]", typeof(CheckPlayerProfileEditPermissionOutputModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@RequestingUserId", reqUserId);
            p[1] = new SqlParameter("@OrganizationId", orgId);
            p[2] = new SqlParameter("@UserId", playerUserId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<CheckPlayerProfileEditPermissionOutputModel>().FirstOrDefault();
        }

        public List<GetCoachListofOrg> GetCoachListofOrg(int userId, int orgId)
        {
            var sp = new StoredProc("[sp.GetAdminExecutiveCoachesOfOrg]", typeof(GetCoachListofOrg));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<GetCoachListofOrg>().ToList();
        }

        public GetMobileAppUpdates_Pagination GetMobileAppUpdates(int pageNumber = 1, int pageSize = 20, int showAll = 1)
        {
            var sp = new StoredProc("[sp.GetMobileAppUpdates]", typeof(MobileAppVersionUpdates), typeof(Pagination));

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@PageNumber", pageNumber);
            p[1] = new SqlParameter("@PageSize", pageSize);
            p[2] = new SqlParameter("@ShowAll", showAll);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new GetMobileAppUpdates_Pagination
            {
                MobileAppUpdates = rl.ToList<MobileAppVersionUpdates>(),
                pagination = paginationItm
            };

            return result;

        }

        public List<GetDetailsToSendPushNotificationModel> GetDetailsToSendPushNotification(string code)
        {
            var sp = new StoredProc("[sp.GetDetailsToSendPushNotification]", typeof(GetDetailsToSendPushNotificationModel));

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@Code", code);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var result = rl.ToList<GetDetailsToSendPushNotificationModel>();
            return result;
        }

        public List<GetDetailsToSendPushNotificationModel> GetDetailsToSendNewAppPushNotification(string code, int appVersion, string smartphonePlatform)
        {
            var sp = new StoredProc("[sp.NewAppPushNotification.GetDetails]", typeof(GetDetailsToSendPushNotificationModel));

            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@Code", code);
            p[1] = new SqlParameter("@AppVersion", appVersion);
            p[2] = new SqlParameter("@SmartphonePlatform", smartphonePlatform);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var result = rl.ToList<GetDetailsToSendPushNotificationModel>();
            return result;
        }

        public void UpdateSendSystemPushNotificationStatus (int notificationId)
        {
            var sp = new StoredProc("[sp.UpdatePushNotificationSentStatus]");

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@NotificationId", notificationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
        }
    }
}
