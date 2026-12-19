using System;
using System.Collections.Generic;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Data.SqlClient;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Message;
using System.Data;

namespace PPN.Service.Organization
{
    public interface IOrganizationService
    {
        void SetupOrganizationWizard(ref OrganizationSetupWizard orgSetup);
        List<OrganizationAppModel> GetOrganizationApp(int userid, int orgId);
        List<OrganizationAppModel> GetPlayerOrganizationApp(int userId);
        void SaveOrganizationApp(ref OrganizationApp_UpdateInput input);
        void DeleteOrganizationApp(ref OrganizationApp_UpdateInput input);
        List<CoachAppModel> GetCoachApp(int userId);
        void SaveCoachApp(ref CoachApp_UpdateInput input);
        void DeleteCoachApp(ref CoachApp_UpdateInput input);
        SearchOutPaginationModel SearchOrg_Player_Coach(OrgSearchModel input);
        OrgGroupPaginationModel GetOrgGroup(OrgGroup_GetInput input);

        OrgGroupMemberPaginationModel GetOrgGroupMember(OrgGroupMember_GetInput input);
        List<OrgGroupMemberShortModel> GetOrgGroupMemberShort(string orgGroupIds);
        void SaveOrgGroup(ref OrgGroup_UpdateInput input);
        void RemoveSubscriptionsUsingEmail(string userEmail, ref string msgType, ref string msgText);
        List<OrgPaymentSettingModel> GetOrgPaymentSetting(int orgId);
        void SaveOrgPaymentSetting(ref OrgPaymentSetting_UpdateInput input);
        List<PPNTransctionFeeModel> GetPPNTransactionFee(int? orgId, int? id);
        void SavePPNTransactionFee(PPNTransactionFee_UpdateInput input);
        void SavePPNTranOrgCommission(PPNTranOrgCommissionUpdateInput input);

        List<EventAmountCollectedModel> GetEventCollectedAmountList(int? orgId, DateTime? StartDate, DateTime? EndDate, string TimeZoneIdentifier);
        List<OrgPaymentEnableModel> GetOrgPaymentEnableList(string name);
        void OrgPaymentEnableUpdate(OrgPaymentEnable_UpdateModel input);
        void UpdatePPNtoOrgPayment(OrgPaymentUpdateInput input);
        List<OrgPaymentFromPPNModel> GetPPNtoOrgPaymentList(OrgPaymentAmount_GetInput input);
        List<OrgPaymentPPNToOrgModel> GetOrgPaymentsList(OrgPaymentDetailList_GetInput input);
        OrgPaymentFromPPNModel GetOrgPaymentById(int orgPaymentId, int requestingUserId);
        List<BankAccount_GetOutput> GetBankAccountList(int orgId, int requestingUserId);
        BankAccount_GetOutput GetBankAccountById(int bankAccountId, int requestingUserId);
        void BankAccountUpdate(ref BankAccount_UpdateInput input);
        void PlayerToGroupUpdate(ref PlayerToGroupUpdateModel model);

        void SaveOrgSharedFile(OrgSharedFileModel inputModel);
        List<OrgSharedFileGetModel> GetOrgSharedFileDetail(int fileId, int organizationId, int userId, string rootUrl);
        void DeleteOrgSharedFile(OrgSharedFileDeleteModel inputModel);

        void DeleteOrgUploatedForPlayer(OrgUploadDocForPlayerDeleteModel inputModel);


        List<MessageSnippet_GetSpModel> GetMessageSnippetList(int orgId, int? requestingUserId = null);
        void MessageSnippetUpdate(ref MessageSnippet_UpdateSpModel input);
        OrgGroupEmailNotif_GetModel GetOrgGroupEmailNotifModel(int orgGroupId, string userIdString, string code);

        OrgAccessToken_GetModel GetOrgAccessToken(int orgId, int requestingUserId);
        void OrgAccessTokenUpdate(ref OrgAccessToken_SpUpdateModel model);
        OrgTokenValidate_GetModel ValidateOrgToken(string tokenGuid);

        List<OrgWithAdminPermissionModel> OrganizationGetAllWithAdminPermission(ref OrgGetAllWithAdminPermissionModel model);
        RecruitingCoachOutputModel_Pagination GetRecruitingCoaches(GetRecruitingCoachInputModel input);
    }
    public class OrganizationService : IOrganizationService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrganizationService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void SetupOrganizationWizard(ref OrganizationSetupWizard orgSetupModel)
        {
            var orgSetup = new StoredProc<OrganizationSetupWizard>().HasName("[sp.OrganizationSetup.wizard]");
            _ppnStoredProcs.ExecSp(orgSetup, orgSetupModel);
        }
        public List<OrganizationAppModel> GetOrganizationApp(int userid, int orgId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userid);
            p[1] = new SqlParameter("@OrganizationId", orgId);
            var sp = new StoredProc("[sp.OrganizationApp.Get]", typeof(OrganizationAppModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrganizationAppModel>();
        }

        public List<OrganizationAppModel> GetPlayerOrganizationApp(int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var sp = new StoredProc("[sp.PlayerOrganizationApp.Get]", typeof(OrganizationAppModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrganizationAppModel>();
        }
        public void SaveOrganizationApp(ref OrganizationApp_UpdateInput input)
        {
            var sp = new StoredProc<OrganizationApp_UpdateInput>().HasName("[sp.OrganizationApp.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void DeleteOrganizationApp(ref OrganizationApp_UpdateInput input)
        {
            var sp = new StoredProc<OrganizationApp_UpdateInput>().HasName("[sp.OrganizationApp.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public List<CoachAppModel> GetCoachApp(int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var sp = new StoredProc("[sp.CoachApp.Get]", typeof(CoachAppModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<CoachAppModel>();
        }
        public void SaveCoachApp(ref CoachApp_UpdateInput input)
        {
            var sp = new StoredProc<CoachApp_UpdateInput>().HasName("[sp.CoachApp.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void DeleteCoachApp(ref CoachApp_UpdateInput input)
        {
            var sp = new StoredProc<CoachApp_UpdateInput>().HasName("[sp.CoachApp.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public SearchOutPaginationModel SearchOrg_Player_Coach(OrgSearchModel input)
        {
            var sp = new StoredProc<OrgSearchModel>(typeof(SearchOutputModel), typeof(Pagination)).HasName("[sp.Search.Org_player_Coach]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgsearch = new SearchOutPaginationModel
            {
                SearchOutputModels = rl.ToList<SearchOutputModel>(),
                Pagination = paginationItm
            };

            return orgsearch;
        }
        public RecruitingCoachOutputModel_Pagination GetRecruitingCoaches(GetRecruitingCoachInputModel input)
        {
            var sp = new StoredProc<GetRecruitingCoachInputModel>(typeof(RecruitingCoachOutputModel), typeof(Pagination)).HasName("[sp.RecruitingCoaches.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var output = new RecruitingCoachOutputModel_Pagination
            {
                RecruitingCoachList = rl.ToList<RecruitingCoachOutputModel>(),
                Pagination = paginationItm
            };

            return output;
        }
        public OrgGroupPaginationModel GetOrgGroup(OrgGroup_GetInput input)
        {
            var sp = new StoredProc<OrgGroup_GetInput>(typeof(OrgGroupModel), typeof(Pagination)).HasName("[sp.OrgGroup.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var result = new OrgGroupPaginationModel
            {
                Groups = rl.ToList<OrgGroupModel>(),
                Pagination = paginationItm
            };
            return result;
        }
        public OrgGroupMemberPaginationModel GetOrgGroupMember(OrgGroupMember_GetInput input)
        {
            var sp = new StoredProc<OrgGroupMember_GetInput>(typeof(OrgGroupMemberModel), typeof(Pagination)).HasName("[sp.OrgGroupMember.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgGroupMemberPaginationModel
            {
                GroupMember = rl.ToList<OrgGroupMemberModel>(),
                Pagination = paginationItm
            };
            return data;
        }
        public List<OrgGroupMemberShortModel> GetOrgGroupMemberShort(string orgGroupIds)
        {
            var sp = new StoredProc("[sp.OrgGroupMember.GetShortList]", typeof(OrgGroupMemberShortModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgGroupIds", orgGroupIds);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgGroupMemberShortModel>();
            return data;
        }
        public void SaveOrgGroup(ref OrgGroup_UpdateInput input)
        {
            var sp = new StoredProc<OrgGroup_UpdateInput>().HasName("[sp.OrgGroup.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        #region OrgPaymentSetting
        public List<OrgPaymentSettingModel> GetOrgPaymentSetting(int orgId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            var sp = new StoredProc("[sp.OrgPaymentSetting.Get]", typeof(OrgPaymentSettingModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPaymentSettingModel>();
        }
        public void SaveOrgPaymentSetting(ref OrgPaymentSetting_UpdateInput input)
        {
            var sp = new StoredProc<OrgPaymentSetting_UpdateInput>().HasName("[sp.OrgPaymentSetting.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        #endregion
        #region PPNTransactionFee
        public List<PPNTransctionFeeModel> GetPPNTransactionFee(int? orgId, int? id)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgId", orgId);
            p[1] = new SqlParameter("@PPNTransactionFeeId", id);
            var sp = new StoredProc("[sp.PPNTransactionFee.Get]", typeof(PPNTransctionFeeModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PPNTransctionFeeModel>();
        }
        public void SavePPNTransactionFee(PPNTransactionFee_UpdateInput input)
        {
            var sp = new StoredProc<PPNTransactionFee_UpdateInput>().HasName("[sp.PPNTransactionFee.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void SavePPNTranOrgCommission(PPNTranOrgCommissionUpdateInput input)
        {
            var sp = new StoredProc<PPNTranOrgCommissionUpdateInput>().HasName("[sp.PPNTranOrgCommission.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        #endregion
        #region EventAmountCollected
        public List<EventAmountCollectedModel> GetEventCollectedAmountList(int? orgId, DateTime? StartDate, DateTime? EndDate, string TimeZoneIdentifier)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@StartDate", StartDate);
            p[2] = new SqlParameter("@EndDate", EndDate);
            p[3] = new SqlParameter("@TimeZoneIdentifier", TimeZoneIdentifier);
            var sp = new StoredProc("[sp.EventFeeCollected.Getlist]", typeof(EventAmountCollectedModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<EventAmountCollectedModel>();
        }
        #endregion
        #region OrgPaymentEnableSetting
        public List<OrgPaymentEnableModel> GetOrgPaymentEnableList(string name)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationName", name);
            var sp = new StoredProc("[sp.OrgPaymentEnable.GetList]", typeof(OrgPaymentEnableModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPaymentEnableModel>();
        }
        public void OrgPaymentEnableUpdate(OrgPaymentEnable_UpdateModel input)
        {
            var sp = new StoredProc<OrgPaymentEnable_UpdateModel>().HasName("[sp.OrgPaymentEnable.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        #endregion
        #region Orgpayment
        public List<OrgPaymentFromPPNModel> GetPPNtoOrgPaymentList(OrgPaymentAmount_GetInput input)
        {
            var sp = new StoredProc<OrgPaymentAmount_GetInput>(typeof(OrgPaymentFromPPNModel)).HasName("[sp.OrgPayment.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrgPaymentFromPPNModel>();

        }
        public List<OrgPaymentPPNToOrgModel> GetOrgPaymentsList(OrgPaymentDetailList_GetInput input)
        {
            var sp = new StoredProc<OrgPaymentDetailList_GetInput>(typeof(OrgPaymentPPNToOrgModel)).HasName("[Rep.OrgPaymentDtl]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrgPaymentPPNToOrgModel>();

        }
        public OrgPaymentFromPPNModel GetOrgPaymentById(int orgPaymentId, int requestingUserId)
        {
            var input = new OrgPaymentAmount_GetInput
            {
                OrgPaymentId = orgPaymentId,
                RequestingUserId = requestingUserId,
                ShowAll = true
            };

            var sp = new StoredProc<OrgPaymentAmount_GetInput>(typeof(OrgPaymentFromPPNModel)).HasName("[sp.OrgPayment.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<OrgPaymentFromPPNModel>().FirstOrDefault();
        }
        public void UpdatePPNtoOrgPayment(OrgPaymentUpdateInput input)
        {
            var sp = new StoredProc<OrgPaymentUpdateInput>().HasName("[sp.OrgPayment.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        #endregion
        #region BankAccount
        public List<BankAccount_GetOutput> GetBankAccountList(int orgId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.BankAccount.Get]", typeof(BankAccount_GetOutput));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<BankAccount_GetOutput>();
        }
        public BankAccount_GetOutput GetBankAccountById(int bankAccountId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.BankAccount.Get]", typeof(BankAccount_GetOutput));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@BankAccountId", bankAccountId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<BankAccount_GetOutput>().FirstOrDefault();
        }
        public void BankAccountUpdate(ref BankAccount_UpdateInput input)
        {
            var sp = new StoredProc<BankAccount_UpdateInput>().HasName("[sp.BankAccount.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void PlayerToGroupUpdate(ref PlayerToGroupUpdateModel model)
        {
            var sp = new StoredProc<PlayerToGroupUpdateModel>().HasName("[sp.GroupMember.Join]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
        #endregion
        #region OrgSharedFile
        public void SaveOrgSharedFile(OrgSharedFileModel inputModel)
        {
            var sp = new StoredProc<OrgSharedFileModel>().HasName("[SF.OrgSharedFile.Save]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public List<OrgSharedFileGetModel> GetOrgSharedFileDetail(int fileId, int organizationId, int userId, string rootUrl)
        {
            var sp = new StoredProc("[SF.OrgSharedFile.GetDetail]", typeof(OrgSharedFileGetModel));
            //var sp = new StoredProc<OrgSharedFileGetModel>().HasName("[SF.OrgSharedFile.GetDetail]");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@FileId", fileId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            p[3] = new SqlParameter("@RootUrl", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgSharedFileGetModel>();
        }

        public void DeleteOrgSharedFile(OrgSharedFileDeleteModel inputModel)
        {

            var sp = new StoredProc<OrgSharedFileDeleteModel>().HasName("[SF.OrgSharedFile.Delete]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void DeleteOrgUploatedForPlayer(OrgUploadDocForPlayerDeleteModel inputModel)
        {
            var sp = new StoredProc<OrgUploadDocForPlayerDeleteModel>().HasName("[SP.OrgPlayeDoc.Delete]");
            _ppnStoredProcs.ExecSp(sp, inputModel);

        }


        #endregion

        #region Message Snippet

        public List<MessageSnippet_GetSpModel> GetMessageSnippetList(int orgId, int? requestingUserId = null)
        {
            var sp = new StoredProc("[sp.MessageSnippet.Get]", typeof(MessageSnippet_GetSpModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@CreatedBy", requestingUserId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<MessageSnippet_GetSpModel>();
        }

        public void MessageSnippetUpdate(ref MessageSnippet_UpdateSpModel input)
        {
            var sp = new StoredProc<MessageSnippet_UpdateSpModel>().HasName("[sp.MessageSnippet.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

        #endregion

        public OrgGroupEmailNotif_GetModel GetOrgGroupEmailNotifModel(int orgGroupId, string userIdString, string code)
        {
            var sp = new StoredProc("[sp.OrgGroupEmailNotifModel.Get]", typeof(NotificationCoachGetListModel), typeof(OrgGroupInfoModel), typeof(OrgGroupMembers));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrgGroupId", orgGroupId);
            p[1] = new SqlParameter("@UserIdString", userIdString);
            p[2] = new SqlParameter("@Code", code);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var data = new OrgGroupEmailNotif_GetModel
            {
                OrgAdminList = rl.ToList<NotificationCoachGetListModel>(),
                OrgGroupDetail = rl.ToList<OrgGroupInfoModel>().FirstOrDefault(),
                OrgGroupMemberList = rl.ToList<OrgGroupMembers>()
            };
            return data;
        }

        #region OrgAccessToken

        public OrgAccessToken_GetModel GetOrgAccessToken(int orgId, int requestingUserId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[sp.OrgAccessToken.Get]", typeof(OrgAccessToken_GetModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgAccessToken_GetModel>().FirstOrDefault();
        }

        public void OrgAccessTokenUpdate(ref OrgAccessToken_SpUpdateModel model)
        {
            var sp = new StoredProc<OrgAccessToken_SpUpdateModel>().HasName("[sp.OrgAccessToken.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public OrgTokenValidate_GetModel ValidateOrgToken(string tokenGuid)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@TokenGUID", tokenGuid);
            var sp = new StoredProc("[sp.ValidateOrgToken]", typeof(OrgTokenValidate_GetModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgTokenValidate_GetModel>().FirstOrDefault();
        }

        #endregion

        public List<OrgWithAdminPermissionModel> OrganizationGetAllWithAdminPermission(ref OrgGetAllWithAdminPermissionModel model)
        {
            var sp = new StoredProc<OrgGetAllWithAdminPermissionModel>(typeof(OrgWithAdminPermissionModel)).HasName("[sp.Organization.GetAllWithAdminPermission]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<OrgWithAdminPermissionModel>();
        }

        public void RemoveSubscriptionsUsingEmail (string userEmail, ref string msgType, ref string msgText)
        {
            var sp = new StoredProc("[sp.RemoveSubscriptionsUsingEmail]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@UserEmail", userEmail);
            p[1] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[2] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[1].Value.ToString();
            msgText = p[2].Value.ToString();
        }
    }
}
