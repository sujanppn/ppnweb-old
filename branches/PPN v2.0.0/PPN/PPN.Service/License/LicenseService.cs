using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.Core;

namespace PPN.Service.License
{
    public interface ILicenseService
    {
        OrganizationActiveLicensePlan OrganizationActiveLicenseGet(int orgId, int? requestingUserId, ref bool shouldBeSuspended, bool roleCheck,  bool isSystemRequest = false);
        void OrgLicenseUpdate(ref OrgLicenseUpdateInputModel model);
        IEnumerable<OrgLicenseListModel> OrgLicenseGetList(); //old

        OrgLicenseBillPaginationModel GetOrgLicenseBill(OrgLicenseBillGetInputModel model);

        OrgLicensePaymentPaginationModel GetOrgLicensePayment(OrgLicensePaymentGetInputModel model);

        OrgLicenseBillTotalGetModel OrgLicenseBillTotalGet(ref OrgLicenseBillTotalGetInputModel model);
        OrgLicenseRenewBillSaveOutputModel OrgLicenseRenewBillSave(int orgLicenseId, ref string msgType, ref string msgText);
        List<PlayerLicenseTobeRenewedModel> PlayerLicenseTobeRenewedListGet();

        PlayerLicenseRenewBillSaveOutputModel PlayerLicenseRenewBillSave(int playerLicenseId, ref string msgType, ref string msgText);
        //Adminpart bill with detail
        void GetOrgActivePlayerCount(OrgActivePlayerCountModel model);
        List<OrgActivePlayerGetModel> GetOrgActivePlayerList(int orgId, int requestingUserId, string activeTagType, DateTime checkDate);


        //Price range
        //For Jobs
        List<IdList> OrgLicenseTobeRenewedListGet();
        List<IdBillTobePaidModel> OrgLicenseBillTobePaidGet();

        void OrgLicensePaymentTriesUpdate(int id);
        List<LicenseTypeViewModel> GetLicenseType(string userType, int organizationId = 0);
        IEnumerable<OrgLicenseListModel> GetOrgLicenseList(string orgName = "", bool havingLicenseOnly = true);
        IEnumerable<LicensceTypeForDdl> GetLicenseTypeForDdl();
        IEnumerable<OrgLicenseHistory> ViewLicenseHistory(int orgId);
        IEnumerable<LicenseFee> GetLicenseFee(int licenseTypeId = 0);
        void UpdateLicenseFee(ref LicenseFeeUpdateModel model);

        void PlayerLicenseAdd(ref PlayerLicenseAddInputModel model);
        void AssignLicenseToPlayer(ref AssignLicenseToPlayerModel model);
        List<PlayerLicenseGetModel> PlayerLicenseGet(int requestingUserId);
        void LicensePaymentUpdate(ref PlayerLicensePaymentModel inputPayment);
        LicensePayableAmountGetModel GetPayableAmount(int playerLicenseBillId);
        void RollBackTransaction(int playerLicenseId);
        void LinkLicenseToOrganization(ref LinkLicenseToOrganizationModel inputModel);
        void CancelLicense(ref PlayerLicenseCancelModel inputModel);
        void ChangeLicense(ref OrganizationLicenseUpdateInputModel inputmodel);

        void ChangeLicenseAdvance(ref OrganizationLicenseAdvanceUpdateInputModel inputmodel);

        OrgLicenseWithPackageGetModel GetLicenseDetailByOrgId(int orgId);

        List<OrgLicenseToBeRenewed> GetOrgLicenseBillToBeRenewed();
        List<OrgTeamLicenseToBeRenewed> GetOrgTeamLicenseBillToBeRenewed();
        void OrgLicenseBillGenerate(ref OrgLicenseBillGenerateModel inputmodel);
        OrgLicenseBillDetailResponseModel OrgLicenseBillDetail(int billId, int? requestingUserId);
        List<OrgLicenseBillToBePaid> OrgLicenseBillTobePaid();
        void OrgLicenseBillNotifyUpdate(int orgLicenseBillId, bool notify = true);
        void OrgLicensePaymentUpdate(ref OrgLicensePaymentSpModel orgLicensePayment);
        BillPaymentCardDetailModel OrgLicensePaymentCardDetail(int paymentId, string paymentGUID);
        List<OrgLicensePendingBill> GetLicensePendingBills(string orgName);

        OrgLicenseNextBillPrviewModel OrgLicenseNextBillPrview(ref OrgLicenseNextBillPrviewInputModel model);
        void OrgLicenseUpgradeChange(ref OrgLicenseChangeUpgradeInputModel model);
        IPagedList<OrgLicenseListModel> GetOrgLicenseListWithPagination(string orgName = "", bool havingLicenseOnly = true, int pageNumber = 1, int pageSize = 20);
        void CancelOrgLicense(ref OrgLicenseCancelModel inputModel);
        OrgLicenseCancelResponseModel OrgLicenseCancelGetNotificationDetail(int licenseId);
        void RollBackOrgLicensePayment(int billId);
        IEnumerable<OrgLicenseToBeDowngradeModel> OrgLicenseToBeDowngraded();
        void DowngradeToBasic(ref OrgLicenseDowngradeModel model);

        IEnumerable<OrgLicensePaidBill> GetLicensePaidBills();
        IPagedList<OrgLicensePaidBill> GetLicensePaidBillsWithPagination(OrgLicenseSearchModel model, int pageSize, int pageNo);


        void PayBill(ref OrgLicensePendingBillPayModel inputModel);

        void OrgLicensePaidAmountRefund(ref OrgLicensePaidAmountRefund inputModel);

        void ExtendTrial(ref OrgTrialLicenseExtendModel inputModel);
        PlayerWithLicensePaginationModel GetPlayerListHavingLicense(int organizationId, bool showAll = false, int pageSize = 20, int pageNumber = 1);
        //void UpdatePaidBill(ref OrgLicenseUpdatePaidBill model);

        OrgLicenseWithPackageGetModel GetAdvanceLicenseDetailByOrgId(int orgId);

        List<OrgLicenseAdvanceToBeImplement> OrgLicenseAdvanceTobeImplement();
        void OrgLicenseAdvanceImplementToCurrent(ref OrgLicenseAdvanceToCurrentImplementModel inputmodel);
    }

    public class LicenseService : ILicenseService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public LicenseService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public OrganizationActiveLicensePlan OrganizationActiveLicenseGet(int orgId, int? requestingUserId, ref bool shouldBeSuspended, bool roleCheck, 
            bool isSystemRequest = false)
        {
            var sp = new StoredProc("[Lc.OrganizationActiveLicense.Get]", typeof(OrganizationActiveLicensePlan));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@IsSystemRequest", isSystemRequest);
            p[3] = new SqlParameter("@RoleCheck", roleCheck);
            p[4] = new SqlParameter("@ShouldBeSuspended", SqlDbType.Bit) { Direction = ParameterDirection.Output };

            var result = _ppnStoredProcs.ExecSp(sp, p);
            shouldBeSuspended = Convert.ToBoolean(p[4].Value.ToString());

            var output =  result.ToList<OrganizationActiveLicensePlan>().FirstOrDefault();
            if(output !=null)
            {
                output.ShouldBeSuspended = shouldBeSuspended;
            }
            return output;
        }

        public void OrgLicenseUpdate(ref OrgLicenseUpdateInputModel model)
        {
            var sp = new StoredProc<OrgLicenseUpdateInputModel>().HasName("[sp.OrgLicense.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public IEnumerable<OrgLicenseListModel> OrgLicenseGetList()
        {
            var sp = new StoredProc("[sp.AllOrgLicense.Get]", typeof(OrgLicenseListModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicenseListModel>();

            return data;
        }

        public List<LicenseTypeViewModel> GetLicenseType(string userType, int organizationId = 0)
        {
            var sp = new StoredProc("[sp.LicenseType.Get]", typeof(LicenseTypeViewModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserType", userType);
            p[1] = new SqlParameter("@OrganizationId", organizationId);

            var result = _ppnStoredProcs.ExecSp(sp, p);
            return result.ToList<LicenseTypeViewModel>();
        }

        public OrgLicenseBillPaginationModel GetOrgLicenseBill(OrgLicenseBillGetInputModel model)
        {
            var sp = new StoredProc<OrgLicenseBillGetInputModel>(typeof(OrgLicenseBillModel), typeof(Pagination)).HasName("[Lc.OrgLicenseBill.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgLicenseBillPaginationModel
            {
                OrgLicenseBillModel = rl.ToList<OrgLicenseBillModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public OrgLicensePaymentPaginationModel GetOrgLicensePayment(OrgLicensePaymentGetInputModel model)
        {
            var sp = new StoredProc<OrgLicensePaymentGetInputModel>(typeof(OrgLicensePaymentModel), typeof(Pagination)).HasName("[Lc.OrgLicensePayment.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgLicensePaymentPaginationModel
            {
                OrgLicensePaymentModel = rl.ToList<OrgLicensePaymentModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public OrgLicenseBillTotalGetModel OrgLicenseBillTotalGet(ref OrgLicenseBillTotalGetInputModel model)
        {
            var sp = new StoredProc<OrgLicenseBillTotalGetInputModel>(typeof(OrgLicenseBillTotalGetModel)).HasName("[Lc.OrgLicenseBillTotal.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<OrgLicenseBillTotalGetModel>().FirstOrDefault();
        }

        public List<IdList> OrgLicenseTobeRenewedListGet()
        {
            var sp = new StoredProc("[Lc.OrgLicense.TobeRenewed]", typeof(IdList));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<IdList>().ToList();
        }
        public List<IdBillTobePaidModel> OrgLicenseBillTobePaidGet()
        {
            var sp = new StoredProc("[Lc.OrgLicenseBill.TobePaid]", typeof(IdList));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<IdBillTobePaidModel>().ToList();
        }

        public OrgLicenseRenewBillSaveOutputModel OrgLicenseRenewBillSave(int orgLicenseId, ref string msgType, ref string msgText)
        {

            var sp = new StoredProc("[Lc.OrgLicenseBill.Save]", typeof(OrgLicenseRenewBillSaveOutputModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrgLicenseId", orgLicenseId);
            p[1] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            p[2] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[1].Value.ToString();
            msgText = p[2].Value.ToString();
            try
            {
                return rl.ToList<OrgLicenseRenewBillSaveOutputModel>().FirstOrDefault();
            }
            catch (Exception ex)
            {
                return null;
            }
        }

        public List<PlayerLicenseTobeRenewedModel> PlayerLicenseTobeRenewedListGet()
        {
            var sp = new StoredProc("[Lc.PlayerLicense.TobeRenewed]", typeof(PlayerLicenseTobeRenewedModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<PlayerLicenseTobeRenewedModel>().ToList();
        }

        public PlayerLicenseRenewBillSaveOutputModel PlayerLicenseRenewBillSave(int playerLicenseId, ref string msgType,
            ref string msgText)
        {
            var sp = new StoredProc("[Lc.PlayerLicenseBill.Save]", typeof(PlayerLicenseRenewBillSaveOutputModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@PlayerLicenseId", playerLicenseId);
            p[1] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };
            p[2] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000) { Direction = ParameterDirection.Output };

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[1].Value.ToString();
            msgText = p[2].Value.ToString();
            try
            {
                return rl.ToList<PlayerLicenseRenewBillSaveOutputModel>().FirstOrDefault();
            }
            catch (Exception ex)
            {
                return null;
            }
        }

        public void GetOrgActivePlayerCount(OrgActivePlayerCountModel model)
        {
            var sp = new StoredProc<OrgActivePlayerCountModel>(typeof(OrgActivePlayerCountModel)).HasName("[Lc.OrgActivePlayer.Count]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<OrgActivePlayerGetModel> GetOrgActivePlayerList(int orgId, int requestingUserId, string activeTagType, DateTime checkDate)
        {
            var sp = new StoredProc("[Lc.OrgActivePlayers.GetList]", typeof(OrgActivePlayerGetModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@OrganizationId", orgId);
            p[2] = new SqlParameter("@PlayerCheckDate", checkDate);
            p[3] = new SqlParameter("@ActiveTagType", activeTagType);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgActivePlayerGetModel>();
        }

        public void OrgLicensePaymentTriesUpdate(int id)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgLicenseBillId", id);
            var sp = new StoredProc("[Lc.OrgLicensePaymentTries.Update]");
            _ppnStoredProcs.ExecSp(sp, p);
        }

        #region suraj
        public IEnumerable<OrgLicenseListModel> GetOrgLicenseList(string orgName, bool havingLicenseOnly)
        {
            var sp = new StoredProc("[sp.AllOrgLicense.Get]", typeof(OrgLicenseListModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@HavingLicenseOnly", havingLicenseOnly);
            p[1] = new SqlParameter("@OrgName", orgName);
            var rl = _ppnStoredProcs.ExecSp(sp, 600, p);
            var data = rl.ToList<OrgLicenseListModel>();

            return data;
        }
        public IEnumerable<LicensceTypeForDdl> GetLicenseTypeForDdl()
        {
            var sp = new StoredProc("[LC.GetLicenseTypeForDdl]", typeof(LicensceTypeForDdl));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<LicensceTypeForDdl>();

            return data;
        }
        public IEnumerable<OrgLicenseHistory> ViewLicenseHistory(int orgId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            var sp = new StoredProc("[LC.LicenseHistory.Get]", typeof(OrgLicenseHistory));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgLicenseHistory>();
        }
        public IEnumerable<LicenseFee> GetLicenseFee(int licenseTypeId = 0)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@LicenseTypeId", licenseTypeId);
            var sp = new StoredProc("[LC.GetLiceseFee]", typeof(LicenseFee));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<LicenseFee>();
        }
        public void UpdateLicenseFee(ref LicenseFeeUpdateModel model)
        {
            var sp = new StoredProc<LicenseFeeUpdateModel>().HasName("[LC.UpdateLicenseFee]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void PlayerLicenseAdd(ref PlayerLicenseAddInputModel model)
        {
            var sp = new StoredProc<PlayerLicenseAddInputModel>().HasName("[Lc.PlayerLicense.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
        public void AssignLicenseToPlayer(ref AssignLicenseToPlayerModel model)
        {
            var sp = new StoredProc<AssignLicenseToPlayerModel>().HasName("[Lc.PlayerLicense.Issue]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
        public List<PlayerLicenseGetModel> PlayerLicenseGet(int requestingUserId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[sp.PlayerLicense.Get_V2]", typeof(PlayerLicenseGetModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PlayerLicenseGetModel>();
        }

        public void LicensePaymentUpdate(ref PlayerLicensePaymentModel inputPayment)
        {
            var sp = new StoredProc<PlayerLicensePaymentModel>().HasName("[Lc.PlayerLicense.Payment.Update]");
            _ppnStoredProcs.ExecSp(sp, inputPayment);
        }

        public LicensePayableAmountGetModel GetPayableAmount(int playerLicenseBillId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@PlayerLicenseBillId", playerLicenseBillId);
            var sp = new StoredProc("[Lc.LicensePayableAmount.Get]", typeof(LicensePayableAmountGetModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<LicensePayableAmountGetModel>().FirstOrDefault();
        }

        public void RollBackTransaction(int playerLicenseId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@PlayerLicenseId", playerLicenseId);
            var sp = new StoredProc("[Lc.PlayerLicense.RollBack]");
            _ppnStoredProcs.ExecSp(sp, p);
        }

        public void LinkLicenseToOrganization(ref LinkLicenseToOrganizationModel inputModel)
        {
            var sp = new StoredProc<LinkLicenseToOrganizationModel>().HasName("[Lc.PlayerLicense.LinkToOrganization]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void CancelLicense(ref PlayerLicenseCancelModel inputModel)
        {
            var sp = new StoredProc<PlayerLicenseCancelModel>().HasName("[Lc.PlayerLicense.CancelLicense]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void ChangeLicense(ref OrganizationLicenseUpdateInputModel inputmodel)
        {
            var sp = new StoredProc<OrganizationLicenseUpdateInputModel>().HasName("[Lc.OrgLicense.Change]");
            //var sp = new StoredProc<OrganizationLicenseUpdateInputModel>().HasName("[sp.OrgLicense.Update]");
            _ppnStoredProcs.ExecSp(sp, inputmodel);
        }

        public void ChangeLicenseAdvance(ref OrganizationLicenseAdvanceUpdateInputModel inputmodel)
        {
            var sp = new StoredProc<OrganizationLicenseAdvanceUpdateInputModel>().HasName("[sp.OrgLicenseAdvance.Update]");
            _ppnStoredProcs.ExecSp(sp, inputmodel);
        }

        public OrgLicenseWithPackageGetModel GetLicenseDetailByOrgId(int orgId)
        {
            var sp = new StoredProc("[Lc.LicenseDetail.Get]", typeof(OrgLicenseGetModel), typeof(PPNPackageModel), typeof(OrgAdvLicenseDtlModel), typeof(AdvancePPNPackageModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgId", orgId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var orgLicenseList = rl.ToList<OrgLicenseGetModel>();
            var orgAdvLicenseDtlModelLsit = rl.ToList<OrgAdvLicenseDtlModel>();

            OrgLicenseGetModel _licenseResponse = null;
            if (orgLicenseList.Count > 0)
                _licenseResponse = orgLicenseList.FirstOrDefault();

            var orgAdvLicenseDtlModel = orgAdvLicenseDtlModelLsit.FirstOrDefault();


            var result = new OrgLicenseWithPackageGetModel
            {
                PPNPackageList = rl.ToList<PPNPackageModel>(),
                OrgLicense = _licenseResponse,
                OrgAdvLicenseDtlModel = orgAdvLicenseDtlModel.OrgLicenseAdvanceId > 0 ? orgAdvLicenseDtlModel : null
            };
            return result;
        }

        public OrgLicenseWithPackageGetModel GetAdvanceLicenseDetailByOrgId(int orgId)
        {
            var sp = new StoredProc("[Lc.LicenseDetail.Get]", typeof(OrgLicenseGetModel), typeof(PPNPackageModel), typeof(OrgAdvLicenseDtlModel), typeof(AdvancePPNPackageModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgId", orgId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var orgLicenseList = rl.ToList<OrgLicenseGetModel>();
            var orgAdvLicenseDtlModelLsit = rl.ToList<OrgAdvLicenseDtlModel>();

            var orgAdvLicenseDtlModel = orgAdvLicenseDtlModelLsit.FirstOrDefault();

            OrgLicenseGetModel _licenseResponse = null;

            if (orgLicenseList.Count > 0)
                _licenseResponse = orgLicenseList.FirstOrDefault();

            var result = new OrgLicenseWithPackageGetModel
            {
                PPNPackageList = rl.ToList<PPNPackageModel>(),
                OrgLicense = _licenseResponse,
                OrgAdvLicenseDtlModel = orgAdvLicenseDtlModel.OrgLicenseAdvanceId > 0 ? orgAdvLicenseDtlModel : null,
                AdvancePPNPackageList = rl.ToList<AdvancePPNPackageModel>(),
            };
            return result;
        }





        public List<OrgLicenseToBeRenewed> GetOrgLicenseBillToBeRenewed()
        {
            var sp = new StoredProc("[Lc.OrgLicense.TobeRenewed]", typeof(OrgLicenseToBeRenewed));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicenseToBeRenewed>();
            return data;
        }

        public List<OrgTeamLicenseToBeRenewed> GetOrgTeamLicenseBillToBeRenewed()
        {
            var sp = new StoredProc("[Lc.OrgTeamLicense.TobeRenewed]", typeof(OrgTeamLicenseToBeRenewed));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgTeamLicenseToBeRenewed>();
            return data;
        }

        public void OrgLicenseBillGenerate(ref OrgLicenseBillGenerateModel inputmodel)
        {
            var sp = new StoredProc<OrgLicenseBillGenerateModel>().HasName("[Lc.OrgLicenseBill.Save]");
            _ppnStoredProcs.ExecSp(sp, inputmodel);
        }

      
        public OrgLicenseBillDetailResponseModel OrgLicenseBillDetail(int billId, int? requestingUserId)
        {
            var sp = new StoredProc("[Lc.OrgLicenseBill.GetDetail]", typeof(OrgLicenseBillDetailModel), typeof(OrgLicensePackageListModel));
            var p = new SqlParameter[3];

            p[0] = new SqlParameter("@OrgLicenseBillId", billId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@IsSystemRequest", true);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var billDetail = rl.ToList<OrgLicenseBillDetailModel>();
            OrgLicenseBillDetailModel response = null;
            if (billDetail.Count > 0)
            {
                response = billDetail[0];
            }

            var result = new OrgLicenseBillDetailResponseModel
            {
                OrgLicenseBillDetail = response,
                OrgLicensePackageList = rl.ToList<OrgLicensePackageListModel>()
            };

            return result;
        }

        public List<OrgLicenseBillToBePaid> OrgLicenseBillTobePaid()
        {
            var sp = new StoredProc("[Lc.OrgLicenseBill.TobePaid]", typeof(OrgLicenseBillToBePaid));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicenseBillToBePaid>();
            return data;
        }

        //Advance License--- get organization advance licenseid
        public List<OrgLicenseAdvanceToBeImplement> OrgLicenseAdvanceTobeImplement()
        {
            var sp = new StoredProc("[Lc.OrgLicenseAdvance.TobeImplement]", typeof(OrgLicenseAdvanceToBeImplement));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicenseAdvanceToBeImplement>();
            return data;
        }

        public void OrgLicenseAdvanceImplementToCurrent(ref OrgLicenseAdvanceToCurrentImplementModel inputmodel)
        {
            var sp = new StoredProc<OrgLicenseAdvanceToCurrentImplementModel>().HasName("[Lc.OrgLicense.AdvanceToCurrent]");
            _ppnStoredProcs.ExecSp(sp, inputmodel);
        }
        //End Advance License Job--- 


        public void OrgLicenseBillNotifyUpdate(int orgLicenseBillId, bool notify = true)
        {
            var sp = new StoredProc("[Lc.OrgLicensePaymentTry_Notify.Update]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgLicenseBillId", orgLicenseBillId);
            p[1] = new SqlParameter("@IsAutoPayment", notify);
            _ppnStoredProcs.ExecSp(sp, p);
        }

        public void OrgLicensePaymentUpdate(ref OrgLicensePaymentSpModel orgLicensePayment)
        {
            var sp = new StoredProc<OrgLicensePaymentSpModel>().HasName("[Lc.OrgLicensePayment]");
            _ppnStoredProcs.ExecSp(sp, orgLicensePayment);
        }

        public BillPaymentCardDetailModel OrgLicensePaymentCardDetail(int paymentId, string paymentGUID)
        {
            var sp = new StoredProc("[Lc.OrgLicenseBillPayment.CardDetail]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@BillPaymentId", paymentId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGUID);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

        public List<OrgLicensePendingBill> GetLicensePendingBills(string orgName)
        {
            var sp = new StoredProc("[Lc.OrgLicensePendingBillAdmin.Get]", typeof(OrgLicensePendingBill));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@Orgname", orgName);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgLicensePendingBill>();
            return data;
        }

        public OrgLicenseNextBillPrviewModel OrgLicenseNextBillPrview(ref OrgLicenseNextBillPrviewInputModel model)
        {
            var sp = new StoredProc<OrgLicenseNextBillPrviewInputModel>(typeof(OrgLicenseNextBillPrviewModel)).HasName("[sp.OrgLicenseNextBill.Preview]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);

            return rl.ToList<OrgLicenseNextBillPrviewModel>().FirstOrDefault();
        }

        public void OrgLicenseUpgradeChange(ref OrgLicenseChangeUpgradeInputModel model)
        {
            var sp = new StoredProc<OrgLicenseChangeUpgradeInputModel>().HasName("[sp.OrgLicensePackage.Change]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public IPagedList<OrgLicenseListModel> GetOrgLicenseListWithPagination(string orgName, bool havingLicenseOnly, int pageNumber, int pageSize)
        {
            var sp = new StoredProc("[sp.AllOrgLicense.Get]", typeof(OrgLicenseListModel), typeof(Pagination));
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@HavingLicenseOnly", havingLicenseOnly);
            p[1] = new SqlParameter("@OrgName", orgName);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@PageSize", pageSize);
            p[4] = new SqlParameter("@ShowAll", false);
            var rl = _ppnStoredProcs.ExecSp(sp, 600, p);
            var tempResult = rl.ToList<OrgLicenseListModel>();

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var totalcount = pageSize;
            if (paginationItm != null)
                totalcount = paginationItm.TotalRecords;
            var result = new PagedList<OrgLicenseListModel>(tempResult, pageNumber - 1, pageSize, totalcount);
            return result;
        }

        public void CancelOrgLicense(ref OrgLicenseCancelModel inputModel)
        {
            var sp = new StoredProc<OrgLicenseCancelModel>().HasName("[Lc.OrgLicense.Cancel]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public OrgLicenseCancelResponseModel OrgLicenseCancelGetNotificationDetail(int licenseId)
        {
            var sp = new StoredProc<OrgLicenseNextBillPrviewInputModel>(typeof(OrgLicenseCancelResponseModel)).HasName("[Lc.OrgLicenseNotification.Get]");
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@LicenseId", licenseId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            return rl.ToList<OrgLicenseCancelResponseModel>().FirstOrDefault();
        }

        public void RollBackOrgLicensePayment(int billId)
        {
            var sp = new StoredProc<OrgLicenseNextBillPrviewInputModel>(typeof(OrgLicenseCancelResponseModel)).HasName("[Lc.RollBackOrgLicensePayment]");
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrgLicenseBillId", billId);
            _ppnStoredProcs.ExecSp(sp, p);
        }

        public IEnumerable<OrgLicenseToBeDowngradeModel> OrgLicenseToBeDowngraded()
        {
            var sp = new StoredProc("[Lc.OrgLicense.TobeDowngraded]", typeof(OrgLicenseToBeDowngradeModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicenseToBeDowngradeModel>().AsEnumerable();
            return data;
        }

        public void DowngradeToBasic(ref OrgLicenseDowngradeModel model)
        {
            var sp = new StoredProc<OrgLicenseDowngradeModel>().HasName("[Lc.OrgLicense.Downgrade]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public IEnumerable<OrgLicensePaidBill> GetLicensePaidBills()
        {
            var sp = new StoredProc("[LC.OrgLicense.PaidBills]", typeof(OrgLicensePaidBill));
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<OrgLicensePaidBill>();
            return data;
        }

        public IPagedList<OrgLicensePaidBill> GetLicensePaidBillsWithPagination(OrgLicenseSearchModel model, int pageNo, int pageSize)
        {
            var sp = new StoredProc("[LC.OrgLicense.PaidBill_Admin.Get]", typeof(OrgLicensePaidBill), typeof(Pagination));
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@SearchText", model.SearchText);
            p[1] = new SqlParameter("@FromDate", model.FromDate);
            p[2] = new SqlParameter("@ToDate", model.ToDate);
            p[3] = new SqlParameter("@PageNumber", pageNo);
            p[4] = new SqlParameter("@PageSize", pageSize);
            p[5] = new SqlParameter("@ShowAll", false);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var tempResult = rl.ToList<OrgLicensePaidBill>().ToList();

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var totalcount = pageSize;
            if (paginationItm != null)
                totalcount = paginationItm.TotalRecords;
            var result = new PagedList<OrgLicensePaidBill>(tempResult, pageNo - 1, pageSize, totalcount);
            return result;
        }

        public void PayBill(ref OrgLicensePendingBillPayModel inputModel)
        {
            var sp = new StoredProc<OrgLicensePendingBillPayModel>().HasName("[Lc.OrgLicensePendingBill_Admin.Pay]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void OrgLicensePaidAmountRefund(ref OrgLicensePaidAmountRefund inputModel)
        {
            var sp = new StoredProc<OrgLicensePaidAmountRefund>().HasName("[Sp.OrgLicense.Refund]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }



        public void ExtendTrial(ref OrgTrialLicenseExtendModel inputModel)
        {
            var sp = new StoredProc<OrgTrialLicenseExtendModel>().HasName("[Lc.OrgLicense.ExtendTrial]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public PlayerWithLicensePaginationModel GetPlayerListHavingLicense(int organizationId, bool showAll = false, int pageSize = 20, int pageNumber = 1)
        {
            var sp = new StoredProc("[LC.usp_PlayerHavingLicenseOnly]", typeof(PlayerWithLicenseModel), typeof(Pagination));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@ShowAll", false);
            p[2] = new SqlParameter("@PageNumber", pageNumber);
            p[3] = new SqlParameter("@PageSize", pageSize);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new PlayerWithLicensePaginationModel
            {
                PlayerWithLicenseListModel = rl.ToList<PlayerWithLicenseModel>(),
                Pagination = paginationItm,
            };
            return data;
        }

        //public void UpdatePaidBill(ref OrgLicenseUpdatePaidBill model)
        //{
        //    var sp = new StoredProc<OrgLicenseUpdatePaidBill>().HasName("[Lc.OrgLicense.PaidBill_Admin.Update]");
        //    _ppnStoredProcs.ExecSp(sp, model);
        //}
        #endregion
    }
}
