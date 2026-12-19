using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;

namespace PPN.Service.Organization
{
    public interface IOrgMembershipService
    {
        OrgMemberShipFeeCategoryPaginationModel GetOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryGetInputModel model);


        Tuple<IEnumerable<OrgMemberShipFeeCategoryModel>, Pagination, MemmberShipTotalCalcModel> GetOrgMemberShipFeeCategoryV2(OrgMemberShipFeeCategoryGetInputModel model);

        void UpdateOrgMemberShipFeeCategory(ref OrgMemberShipFeeCategoryInputModel model);
        void UpdateOrgMembershipRegistration(ref OrgMembershipRegistrationInputModel model);
        OrgMemberListPaginationModel GetOrgMemberList(OrgMemberGetCommon_InputModel model);
        OrgMembershipLookupModel OrgMembershipLookup(int? userId);
        OrgMembershipDetailModel GetOrgMemberDetail(OrgMemberGetDetail_InputModel model);
        void OrgMembershipPaymentUpdate(ref OrgMembershipPayment_SpInputModel model);

        OrgMembershipPaymentSettingUpdateOutputModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingUpdate_SpInputModel model);
        OrgMembershipPaymentSettingGetOutputModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingGet_SpInputModel model);

        // void OrgCashCheckPayByCoachSave(ref OrgMembershipPayment_SpInputModel model);

        BillPaymentCardDetailModel OrgMembershipPaymentCardDetail(int paymentId = 0, string paymentGuid = "");
        void OrgMembershipPaymentRefund(ref OrgMembershipPaymentRefundInput model);
        OrgMembershipBillPaginationModel OrgMembershipBillGet(OrgMembershipBillGetInputModel model);
        void OrgMemberShipCancel(ref OrgMemberShipCancelInputModel model);
        void OrgMemberShipResume(ref OrgMemberShipResumeInputModel model);
        List<IdList> OrgMembershipBillTobeGenerated();
        void OrgMembershipBillGenerate(ref OrgMembershipBillGenerateInputModel input);
        List<IdBillTobePaidModel> OrgMembershipBillTobePaid();
        void OrgMembershipBillNotifyUpdate(int orgMembershipBillId, bool notify = true);
        OrgMembershipBillDetailModel OrgMembershipBillDetail(int orgMembershipBillId, int? requestingUserId);
        List<PlayerOrgMembership> PlayerOrgMembershipList(int userId, int requestingUserId, string rootUrl);

        void OrgMembershipBillDelete(ref OrgMembershipBillDelete_SpInputModel model);
        void OrgMembershipBillUpdate(ref OrgMembershipBillUpdate_SpInputModel model);

        void OrgMembershipPaymentErrorLog(int? orgMembershipPaymentId, string errorRemarks, int requestingUserId);
        OrgMembershipBGManualInputModel OrgMembershipManualBillGenerate(OrgMembershipBGManualInputModel model);
        
        void OrgMembershipPaymentPartialUpdate(ref OrgMembershipPaymentPartial_SpInputModel model);

    }
    public class OrgMembershipService : IOrgMembershipService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public OrgMembershipService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        /// <summary>
        /// 
        /// </summary>
        /// <returns>OrgMembershipRegistrationId list</returns>
        public List<IdList> OrgMembershipBillTobeGenerated()
        {
            var sp = new StoredProc("[sp.OrgMembershipBill.TobeGenerated]", typeof(IdList));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<IdList>().ToList();
        }

        public List<IdBillTobePaidModel> OrgMembershipBillTobePaid()
        {
            var sp = new StoredProc("[sp.OrgMembershipBill.TobePaid]", typeof(IdBillTobePaidModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<IdBillTobePaidModel>().ToList();
        }

        public void OrgMembershipBillGenerate(ref OrgMembershipBillGenerateInputModel input)
        {
            var sp = new StoredProc<OrgMembershipBillGenerateInputModel>().HasName("[sp.OrgMembershipBill.Save]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public OrgMembershipBillDetailModel OrgMembershipBillDetail(int orgMembershipBillId, int? requestingUserId)
        {
            var sp = new StoredProc("[sp.OrgMembershipBill.Getdetail]", typeof(OrgMembershipBillDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgMembershipBillId", orgMembershipBillId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            try
            {
                return rl.ToList<OrgMembershipBillDetailModel>().FirstOrDefault();
            }
            catch (Exception ex)
            {
                return null;
            }

        }

        public void OrgMembershipBillNotifyUpdate(int orgMembershipBillId, bool notify = true)
        {
            var sp = new StoredProc("[sp.OrgMembershipBill.NotifyUpdate]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgMembershipBillId", orgMembershipBillId);
            p[1] = new SqlParameter("@Notify", notify);
            try
            {
                var rl = _ppnStoredProcs.ExecSp(sp, p);
            }
            catch (Exception ex)
            {
            }
        }

        public OrgMemberShipFeeCategoryPaginationModel GetOrgMemberShipFeeCategory(OrgMemberShipFeeCategoryGetInputModel model)
        {
            var sp = new StoredProc<OrgMemberShipFeeCategoryGetInputModel>(typeof(OrgMemberShipFeeCategoryModel), typeof(Pagination)).HasName("[sp.OrgMemberShipFeeCategory.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgMemberShipFeeCategoryPaginationModel
            {
                OrgMemberShipFeeCategory = rl.ToList<OrgMemberShipFeeCategoryModel>(),
                Pagination = paginationItm
            };
            return data;
        }


        public Tuple<IEnumerable<OrgMemberShipFeeCategoryModel>, Pagination, MemmberShipTotalCalcModel> GetOrgMemberShipFeeCategoryV2(OrgMemberShipFeeCategoryGetInputModel model)
        {
            var sp = new StoredProc<OrgMemberShipFeeCategoryGetInputModel>(typeof(OrgMemberShipFeeCategoryModel), typeof(Pagination), typeof(MemmberShipTotalCalcModel)).HasName("[sp.OrgMemberShipFeeCategory.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();

            var memmberShipTotalCalcModelList = rl.ToList<MemmberShipTotalCalcModel>();

            Pagination paginationItm = null;
            MemmberShipTotalCalcModel memmberShipTotalCalcModel = null;

            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            if (memmberShipTotalCalcModelList.Count > 0) { memmberShipTotalCalcModel = memmberShipTotalCalcModelList[0]; }

            var data = rl.ToList<OrgMemberShipFeeCategoryModel>();

            //var data = new OrgMemberShipFeeCategoryPaginationModel
            //{
            //    OrgMemberShipFeeCategory = rl.ToList<OrgMemberShipFeeCategoryModel>(),
            //    Pagination = paginationItm
            //};
            //return data;
            return new Tuple<IEnumerable<OrgMemberShipFeeCategoryModel>, Pagination, MemmberShipTotalCalcModel>(data, paginationItm, memmberShipTotalCalcModel);
        }



        public void UpdateOrgMemberShipFeeCategory(ref OrgMemberShipFeeCategoryInputModel model)
        {
            var sp = new StoredProc<OrgMemberShipFeeCategoryInputModel>().HasName("[sp.OrgMemberShipFeeCategory.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void UpdateOrgMembershipRegistration(ref OrgMembershipRegistrationInputModel model)
        {
            var sp = new StoredProc<OrgMembershipRegistrationInputModel>().HasName("[sp.OrgMembershipRegistration.UpdateBulk]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public OrgMemberListPaginationModel GetOrgMemberList(OrgMemberGetCommon_InputModel model)
        {
            var sp = new StoredProc<OrgMemberGetCommon_InputModel>(typeof(OrgMemberListModel), typeof(Pagination)).HasName("[sp.OrgMembershipRegistration.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgMemberListPaginationModel
            {
                OrgMemberList = rl.ToList<OrgMemberListModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public OrgMembershipLookupModel OrgMembershipLookup(int? userId)
        {
            var sp = new StoredProc("[sp.OrgMembershipLookup.Get]", typeof(OrgMembershipLookup));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            // var data = rl.ToList<OrgMembershipLookupModel>();
            var data = new OrgMembershipLookupModel
            {
                OrgMembershipLookupList = rl.ToList<OrgMembershipLookup>()
            };
            return data;
        }

        public OrgMembershipDetailModel GetOrgMemberDetail(OrgMemberGetDetail_InputModel model)
        {
            var sp = new StoredProc<OrgMemberGetDetail_InputModel>(typeof(OrgMembershipDetailModel)).HasName("[sp.OrgMembershipRegistration.GetForPlayer]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<OrgMembershipDetailModel>().LastOrDefault();
            return data;
        }

        public void OrgMembershipPaymentUpdate(ref OrgMembershipPayment_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipPayment_SpInputModel>().HasName("[sp.OrgMembershipPayment.update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgMembershipPaymentPartialUpdate(ref OrgMembershipPaymentPartial_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipPaymentPartial_SpInputModel>().HasName("[sp.OrgMembershipPayment.update_Partial]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgMembershipPaymentErrorLog(int? orgMembershipPaymentId, string errorRemarks, int requestingUserId)
        {
            var sp = new StoredProc("[OrgMembershipPayment.CardPaymentErrorLog]");
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrgMembershipPaymentId", orgMembershipPaymentId);
            p[1] = new SqlParameter("@ErrorRemarks", errorRemarks);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            try
            {
                var rl = _ppnStoredProcs.ExecSp(sp, p);
            }
            catch (Exception ex)
            {
            }
        }

        public void OrgMembershipBillDelete(ref OrgMembershipBillDelete_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipBillDelete_SpInputModel>().HasName("[sp.OrgMembershipBill.Delete]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgMembershipBillUpdate(ref OrgMembershipBillUpdate_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipBillUpdate_SpInputModel>().HasName("[sp.OrgMembershipBill.UPDATE]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public BillPaymentCardDetailModel OrgMembershipPaymentCardDetail(int paymentId = 0, string paymentGuid = "")
        {
            var sp = new StoredProc("[Sp.OrgMembershipPayment.CardDetail]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgMembershipPaymentId", paymentId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

        public void OrgMembershipPaymentRefund(ref OrgMembershipPaymentRefundInput model)
        {
            var sp = new StoredProc<OrgMembershipPaymentRefundInput>().HasName("[Sp.OrgMembershipPayment.Refund]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public OrgMembershipBillPaginationModel OrgMembershipBillGet(OrgMembershipBillGetInputModel model)
        {
            var sp = new StoredProc<OrgMembershipBillGetInputModel>(typeof(OrgMembershipBillModel), typeof(Pagination)).HasName("[sp.OrgMembershipBill.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new OrgMembershipBillPaginationModel
            {
                OrgMembershipBill = rl.ToList<OrgMembershipBillModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public void OrgMemberShipCancel(ref OrgMemberShipCancelInputModel model)
        {
            var sp = new StoredProc<OrgMemberShipCancelInputModel>().HasName("[sp.OrgMemberShipRegistration.Cancel]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgMemberShipResume(ref OrgMemberShipResumeInputModel model)
        {
            var sp = new StoredProc<OrgMemberShipResumeInputModel>().HasName("[sp.OrgMemberShipRegistration.Resume]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public List<PlayerOrgMembership> PlayerOrgMembershipList(int userId, int requestingUserId, string rootUrl)
        {
            var sp = new StoredProc("[sp.OrgMembershipAll.GetForPlayer]", typeof(PlayerOrgMembership));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserId", userId);
            p[1] = new SqlParameter("@RootUrl", rootUrl);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<PlayerOrgMembership>();
            return data;
        }

        public OrgMembershipPaymentSettingUpdateOutputModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingUpdate_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipPaymentSettingUpdate_SpInputModel>(typeof(OrgMembershipPaymentSettingUpdateOutputModel)).HasName("[sp.OrgMembershipPaymentSetting.UPDATE]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<OrgMembershipPaymentSettingUpdateOutputModel>().FirstOrDefault();
            return data;
        }

        public OrgMembershipPaymentSettingGetOutputModel OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingGet_SpInputModel model)
        {
            var sp = new StoredProc<OrgMembershipPaymentSettingGet_SpInputModel>(typeof(OrgMembershipPaymentSettingGetOutputModel)).HasName("[sp.OrgMembershipPaymentSetting.GET]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<OrgMembershipPaymentSettingGetOutputModel>().FirstOrDefault();
            return data;
        }

        public OrgMembershipBGManualInputModel OrgMembershipManualBillGenerate(OrgMembershipBGManualInputModel model)
        {
            var sp = new StoredProc<OrgMembershipBGManualInputModel>().HasName("[sp.OrgMembershipBill.manualSave]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return model;
        }

    }
}
