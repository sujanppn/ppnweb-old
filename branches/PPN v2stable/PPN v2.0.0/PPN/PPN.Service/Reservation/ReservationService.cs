using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Reservation;
using Repository.Pattern.Repositories;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Payment;

namespace PPN.Service.Reservation
{
    public interface IReservationService
    {
        List<ReservationTypeSelectListModel> GetReservationTypeSelectList(int reservationTypeId);
        void ReservationTypeUpdate(ref ReservationTypeSaveInputModel model);
        void GetReservationLookupJSON(ref string lookupJSON, string lookupFor = "ALL");
        void ReservationBookAndPayUpdate(ref ReservationBookAndPayModel model);
        void ReservationPayOnlyUpdate(ref ReservationPayOnlyModel model);
        void IsAlreadyPaid(ref ReservationPaymentCheckModel check);
        void GetMyReservations(ref string jsonOutput, MyReservationModel model);
        void CheckStationHourIsValid(ref ReservationAvailabilityModel model);

        ReservationDetailModel GetReservationDetail(Int64 reservationId, int requestingUserId);
        ReservationSuccessResponseModel GetPaymentSuccessMessage(string AuthorizationTransactionCode);
        ReservationSuccessResponseModel GetReservationSuccessMessage(string ParamId, int userId);
        List<ReservationCalendarListModel> GetReservationCalendarList(ReservationParamModel model);
        BillPaymentCardDetailModel GetCardDetails(int billingAddressId);
        List<ReservationFeeDetailModel> GetFeeDetails(ReservationAvailabilityModel model);
        List<LocationHavingStation> GetLocationHavingStations(int organizationId, int userId, bool showAll);

        void ReservationUpdate(ref ReservationModel model);
        void CancelReservation(ref ReservationCancelModel model);
        List<AvailableStations> GetAvailableStations(AvailableStationParamModel input);
        ReservationReportResponseModel GetReservationReportMain(ReservationReportFilterModel model);
        List<ReservedByLookupModel> GetReservedByLookup(int organizationId, string searchText);
        void SendReservationRequest(ref ReservationRequestModel model);
        void ReservationApproveReject(ref ReservationApproveRejectModel model);
        ReservationRequestDetailModel GetReservationRequestDetail(int requestId, int requestingUserId);

        #region 26hr
        List<ReservationConfirmation26HrGetModel> GetReservationConfirmation26HrDetail();
        ReservationNotificationResponseModel GetReservationNotificationDetail(ReservationConfirmation26HrGetModel model);
        #endregion
        List<ReservationAutoPaymentGet> GetDetailsForReservationPayment(string reminderType);
        void UpdateReservationNotification(Int64 ReservationId);
        List<ReservationApprovalListGet> GetReservationApprovalList(int organizationId);
        //bool? GetReservationPaymentSettings(int organizationId, int requestingUserId);
        ReservationSettingDisplayModel GetOrganizationSettingValue(int organizationId, string settingName, int requestingUserId);
        void ReservationUpdate_V2(ref ReservationUpdateV2Model input);
        OrgPaymentSettingByPPN GetPPNSettings(int organizationId);
        void ReservationSettingUpdate(ref ReservationSettingModel input);
        void GetReservationConfig(ref string configJson, int organizationId, int userId);
        ReservationDiscountResponseModel ApplyCouponCode(ref ReservationDiscountModel input);
        void ReservationNotificationDateUpdate(Int64 reservationId);
        void ReservationPaymentDateUpdate(Int64 reservationId);
        void LogPaymentFailure(ReservationFailureLog log);
        List<OrgAdminUserId> GetOrgAdminUserIds(int organizationId);
        ReservationLocationGetModel GetReservationDatesForLocation(Int64? locationId, bool? wholeDay, bool? isEntireLocation, string recurringDatesXml, ref string msgType, ref string msgText);
        //void ReservationBookAndPayUpdateV2(ref ReservationBookAndPayModelV3 input);
        void ReservationBookAndPayUpdateV2(ref ReservationModelV4 input);
        void ModifyReservation(ref ReservationModificationModel inputModel);
        List<ReservationPaymentReportModel> GetReservationPaymentReport(ReservationPaymentReport_InputModel model);
        List<ReservationDetailForNotification> GetReservationDetailForNotification(Int64 reservationId, bool isAutoPay = false);
        ReservationEmailResponseModel GetReservationEmailResponse(Int64 reservationId, bool isGroup = false);
        ReservationEmailResponseModel GetReservationRequestEmailResponse(int requestId);
        ReservationNotificationResponseModel GetNotificationResponse(long reservationId, bool isNew = false);
        ReservationNotificationResponseModel GetRequestNotificationResponse(int reservationId);
        void ReservePublicStation(ref ReservePublicStationModel input);
        NotificationPaymentDetailModel ValidateReservation(ref ReservationBookAndPayModelV3 model);
        ReservationPayableAmountGetModel GetPayableAmount(Int64 reservationId);
        void UpdateReservationPayment(ref ReservationPaymentModelV4 model);

        void RollBackReservation(long reservationId);
        void PaymentSettlementUpdate(ref PaymentSettlementModel inputModel);
        void RefundReservation(ref ReservationRefundModel inputModel);
        void RefundReservationPayment(ref ReservationRefundPayment_SpInputModel inputModel);
        ReservationRefundDetailCheck_SpOutputModel ReservationRefundDetailCheck(ref ReservationRefundCheck_SpInputModel input);
        void ReservationCancelRollBack(Int64 reservationId, bool isGroupRefund, string paymentGuid);
        void CancelAndRefundReservationPayment(ref ReservationRefundPayment_SpInputModel inputModel);
        List<NotificationCoachGetListModel> GetReservationNotificationReceiverList(ReservationNotification_SpInputModel input);
        NotifEmailUsers GetOrgAdminsForNotifAndEmail(string code, bool forAdmin, int orgId, Int64 reservationId);
    }
    public class ReservationService : IReservationService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        private readonly StoredProc<ReservationBookAndPayModel> _reservationBookAndPayRecurrenceModel = new StoredProc<ReservationBookAndPayModel>().HasName("[sp.ReservationBookAndPay.Recurrence.Save]");
        private readonly StoredProc<ReservationPayOnlyModel> _reservationPayOnlyModel = new StoredProc<ReservationPayOnlyModel>().HasName("[sp.ReservationPayment.Update]");
        private readonly StoredProc<ReservationPaymentCheckModel> _reservationPaymentCheckModel = new StoredProc<ReservationPaymentCheckModel>().HasName("[sp.ReservationPayment.Check]");
        private readonly StoredProc<ReservationPayOnlyModel> _reservationPayRecurrenceModel = new StoredProc<ReservationPayOnlyModel>().HasName("[sp.ReservationPay.Recurrence.Save]");
        private readonly StoredProc<ReservationAvailabilityModel> _reservationStationHourIsValid = new StoredProc<ReservationAvailabilityModel>().HasName("[sp.ValidateStationHours]");
        private readonly StoredProc<ReservationModel> _reservationModelUpdate = new StoredProc<ReservationModel>().HasName("[sp.Reservation_V2.Update]");
        private readonly StoredProc<ReservationCancelModel> _reservationCancel = new StoredProc<ReservationCancelModel>().HasName("[sp.Reservation.Cancel]");
        private readonly StoredProc<ReservationRequestModel> _reservationRequest = new StoredProc<ReservationRequestModel>().HasName("[sp.Reservation.Request.Update]");
        private readonly StoredProc<ReservationApproveRejectModel> _reservationApproveReject = new StoredProc<ReservationApproveRejectModel>().HasName("[sp.Reservation.ApproveReject.Update]");

        public ReservationService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public ReservationSettingDisplayModel GetOrganizationSettingValue(int organizationId, string settingName, int requestingUserId)
        {
            var sp = new StoredProc("[sp.Reservation.Setting.Get]", typeof(ReservationSettingDisplayModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SettingName", settingName);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ReservationSettingDisplayModel>().FirstOrDefault();
        }
        public void GetReservationLookupJSON(ref string lookupJSON, string lookupFor = "ALL")
        {
            var sp = new StoredProc("[sp.Reservation.GetLookupJSON]");
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@LookupForCSV", lookupFor);
            p[1] = new System.Data.SqlClient.SqlParameter("@LookupJSON", SqlDbType.VarChar, 88000);
            p[1].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJSON = p[1].Value.ToString();
        }
        public void ReservationBookAndPayUpdate(ref ReservationBookAndPayModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationBookAndPayRecurrenceModel, model);
        }
        public void ReservationPayOnlyUpdate(ref ReservationPayOnlyModel model)
        {
            if (!string.IsNullOrEmpty(model.ReservationIdCsv))
            {
                _ppnStoredProcs.ExecSp(_reservationPayRecurrenceModel, model);
            }
            else
            {
                _ppnStoredProcs.ExecSp(_reservationPayOnlyModel, model);
            }
        }
        public void IsAlreadyPaid(ref ReservationPaymentCheckModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationPaymentCheckModel, model);
        }
        public ReservationDetailModel GetReservationDetail(Int64 reservationId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.ReservationDetail.Get]", typeof(ReservationDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ReservationDetailModel>().FirstOrDefault();
            return data;
        }
        public BillPaymentCardDetailModel GetCardDetails(int billingAddressId)
        {
            var sp = new StoredProc("[sp.ReservationCardDetail.Get]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@BillingAddressId", billingAddressId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }
        public List<ReservationCalendarListModel> GetReservationCalendarList(ReservationParamModel model)
        {
            var sp = new StoredProc<ReservationParamModel>(typeof(ReservationCalendarListModel)).HasName("[sp.ReservationCalendarList.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<ReservationCalendarListModel>().ToList();
            return data;
        }
        public List<ReservationFeeDetailModel> GetFeeDetails(ReservationAvailabilityModel model)
        {
            var sp = new StoredProc<ReservationAvailabilityModel>(typeof(ReservationFeeDetailModel)).HasName("[sp.ReservationFeeDetail.Get_V2]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<ReservationFeeDetailModel>().ToList();
            return data;
        }
        public List<ReservationTypeSelectListModel> GetReservationTypeSelectList(int reservationTypeId)
        {
            var sp = new StoredProc("[sp.ReservationType.Get]", typeof(ReservationTypeSelectListModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@ReservationTypeId", reservationTypeId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ReservationTypeSelectListModel>().ToList();
            return data;
        }
        public List<LocationHavingStation> GetLocationHavingStations(int organizationId, int userId, bool showAll)
        {
            var sp = new StoredProc("[sp.LocationHavingStation.Get]", typeof(LocationHavingStation));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@RequestingUserId", userId);
            p[2] = new SqlParameter("@ShowAll", showAll);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<LocationHavingStation>().ToList();

            return data;
        }
        public ReservationSuccessResponseModel GetPaymentSuccessMessage(string AuthorizationTransactionCode)
        {
            var sp = new StoredProc("[sp.ReservationPaymentSuccessMessage.Get]", typeof(ReservationDetailResponse), typeof(ReservationPaymentTotalResponse));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@TransactionCode", AuthorizationTransactionCode);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var paymentTotalResponse = rl.ToList<ReservationPaymentTotalResponse>();
            ReservationPaymentTotalResponse response = null;
            if (paymentTotalResponse.Count > 0)
            {
                response = paymentTotalResponse[0];
            }

            var result = new ReservationSuccessResponseModel
            {
                ReservationDetailResponse = rl.ToList<ReservationDetailResponse>(),
                ReservationPaymentTotalResponse = response
            };

            return result;
        }
        public void GetMyReservations(ref string jsonOutput, MyReservationModel model)
        {
            var sp = new StoredProc("[sp.MyReservation.Get]");
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[6];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", model.OrganizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@ReservedBy", model.ReservedBy);
            p[2] = new System.Data.SqlClient.SqlParameter("@StartDate", model.StartDate);
            p[3] = new System.Data.SqlClient.SqlParameter("@EndDate", model.EndDate);
            p[4] = new System.Data.SqlClient.SqlParameter("@LocationId", model.LocationId);
            p[5] = new System.Data.SqlClient.SqlParameter("@JsonOutput", SqlDbType.VarChar, 88000);
            p[5].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            jsonOutput = p[5].Value.ToString();
        }
        public void CheckStationHourIsValid(ref ReservationAvailabilityModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationStationHourIsValid, model);
        }
        public void ReservationUpdate(ref ReservationModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationModelUpdate, model);
        }
        public List<AvailableStations> GetAvailableStations(AvailableStationParamModel model)
        {
            var sp = new StoredProc<AvailableStationParamModel>(typeof(AvailableStations)).HasName("[sp.Reservation.AvailableStations.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<AvailableStations>().ToList();
            return data;
        }
        public void CancelReservation(ref ReservationCancelModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationCancel, model);
        }
        public ReservationReportResponseModel GetReservationReportMain(ReservationReportFilterModel model)
        {
            var sp = new StoredProc<ReservationReportFilterModel>(typeof(ReservationReportSummary), typeof(ReservationReportList), typeof(Pagination)).HasName("[sp.Reservation.Report.Main]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var reportSummary = rl.ToList<ReservationReportSummary>();
            ReservationReportSummary _response = null;
            if (reportSummary.Count > 0) { _response = reportSummary.FirstOrDefault(); }

            var pagination = rl.ToList<Pagination>();
            Pagination _pagination = null;
            if (pagination.Count > 0) { _pagination = pagination.FirstOrDefault(); }

            var result = new ReservationReportResponseModel
            {
                ReservationReportList = rl.ToList<ReservationReportList>(),
                ReservationReportSummary = _response,
                Pagination = _pagination
            };
            return result;
        }
        public List<ReservedByLookupModel> GetReservedByLookup(int organizationId, string searchText)
        {
            var sp = new StoredProc("[sp.Reservation.ReservedBy.Lookup]", typeof(ReservedByLookupModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@SearchText", searchText);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ReservedByLookupModel>().ToList();
            return data;
        }

        public List<ReservationConfirmation26HrGetModel> GetReservationConfirmation26HrDetail()
        {
            var sp = new StoredProc("[sp.Reservation.Confirmation26hr.Get]", typeof(ReservationConfirmation26HrGetModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<ReservationConfirmation26HrGetModel>();
        }
        public List<ReservationAutoPaymentGet> GetDetailsForReservationPayment(string reminderType)
        {
            var sp = new StoredProc("[sp.Reservation.PaymentDetails.Get]", typeof(ReservationAutoPaymentGet));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<ReservationAutoPaymentGet>();
        }
        public void UpdateReservationNotification(Int64 ReservationId)
        {
            var sp = new StoredProc("[sp.Reservation.Notification.Update]");
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@ReservationId", ReservationId);
            _ppnStoredProcs.ExecSp(sp, p);
        }

        #region Reservation Request
        public void SendReservationRequest(ref ReservationRequestModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationRequest, model);
        }
        public void ReservationApproveReject(ref ReservationApproveRejectModel model)
        {
            _ppnStoredProcs.ExecSp(_reservationApproveReject, model);
        }
        public ReservationRequestDetailModel GetReservationRequestDetail(int requestId, int requestingUserId)
        {
            var sp = new StoredProc("[sp.Reservation.Request.GetDetail]", typeof(ReservationRequestDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestId", requestId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<ReservationRequestDetailModel>().FirstOrDefault();
            return data;
        }
        public List<ReservationApprovalListGet> GetReservationApprovalList(int organizationId)
        {
            var sp = new StoredProc("[sp.Reservation.Request.ListForApproval]", typeof(ReservationApprovalListGet));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ReservationApprovalListGet>();
        }
        #endregion Reservation Request
        public void ReservationUpdate_V2(ref ReservationUpdateV2Model input)
        {
            var sp = new StoredProc<ReservationUpdateV2Model>().HasName("[sp.Reservation.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public ReservationSuccessResponseModel GetReservationSuccessMessage(string paramId, int userId)
        {
            var sp = new StoredProc("[sp.ReservationSuccessMessage.Get]", typeof(ReservationDetailResponse), typeof(ReservationPaymentTotalResponse));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ParamId", paramId);
            p[1] = new SqlParameter("@RequestingUserId", userId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var paymentTotalResponse = rl.ToList<ReservationPaymentTotalResponse>();
            ReservationPaymentTotalResponse response = null;
            if (paymentTotalResponse.Count > 0)
            {
                response = paymentTotalResponse[0];
            }

            var result = new ReservationSuccessResponseModel
            {
                ReservationDetailResponse = rl.ToList<ReservationDetailResponse>(),
                ReservationPaymentTotalResponse = response
            };

            return result;
        }
        public OrgPaymentSettingByPPN GetPPNSettings(int organizationId)
        {
            var sp = new StoredProc("[sp.OrgPaymentSettingByPPN.Get]", typeof(OrgPaymentSettingByPPN));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPaymentSettingByPPN>().FirstOrDefault();
        }
        public void ReservationSettingUpdate(ref ReservationSettingModel input)
        {
            var sp = new StoredProc<ReservationSettingModel>().HasName("[sp.Reservation.Setting.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void GetReservationConfig(ref string configJson, int organizationId, int userId)
        {
            var sp = new StoredProc("[sp.Reservation.GetConfig]");
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            p[1] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", userId);
            p[2] = new System.Data.SqlClient.SqlParameter("@ConfigJson", SqlDbType.VarChar, 80000);
            p[2].Direction = ParameterDirection.Output;
            _ppnStoredProcs.ExecSp(sp, p);
            configJson = p[2].Value.ToString();
        }
        public ReservationDiscountResponseModel ApplyCouponCode(ref ReservationDiscountModel input)
        {
            var sp = new StoredProc<ReservationDiscountModel>(typeof(ReservationDiscountResponseModel)).HasName("[sp.Reservation.Discount.Calc]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var data = rl.ToList<ReservationDiscountResponseModel>().FirstOrDefault();
            return data;
        }
        public void ReservationNotificationDateUpdate(long reservationId)
        {
            var sp = new StoredProc("[sp.Reservation.NotificationDate.Update]");
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@ReservationId", reservationId);
            _ppnStoredProcs.ExecSp(sp, p);
        }
        public void ReservationPaymentDateUpdate(long reservationId)
        {
            var sp = new StoredProc("[sp.Reservation.PaymentDate.Update]");
            SqlParameter[] p = new SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@ReservationId", reservationId);
            _ppnStoredProcs.ExecSp(sp, p);
        }
        public void LogPaymentFailure(ReservationFailureLog log)
        {
            var sp = new StoredProc<ReservationFailureLog>().HasName("[sp.Reservation.Failure.Log]");
            _ppnStoredProcs.ExecSp(sp, log);
        }
        public List<OrgAdminUserId> GetOrgAdminUserIds(int organizationId)
        {
            var sp = new StoredProc("[sp.GetOrgAdminUserIds]", typeof(OrgAdminUserId));
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgAdminUserId>().ToList();
            return data;
        }
        public ReservationLocationGetModel GetReservationDatesForLocation(Int64? locationId, bool? wholeDay, bool? isEntireLocation, string recurringDatesXml,
            ref string msgType, ref string msgText)
        {
            var sp = new StoredProc("[sp.Reservation.ByLocation.Get]", typeof(ReservationFeeDetailModel), typeof(LocationFee));
            SqlParameter[] p = new SqlParameter[6];
            p[0] = new SqlParameter("@LocationId", locationId);
            p[1] = new SqlParameter("@WholeDay", wholeDay);
            p[2] = new SqlParameter("@RecurringDatesXml", recurringDatesXml);
            p[3] = new SqlParameter("@IsEntireLocation", isEntireLocation);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 10) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 200) { Direction = ParameterDirection.Output };

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();

            if (msgType == "ERROR")
                return new ReservationLocationGetModel();

            var locationFee = rl.ToList<LocationFee>();
            LocationFee response = null;
            if (locationFee.Count > 0)
            {
                response = locationFee[0];
            }

            var result = new ReservationLocationGetModel
            {
                ReservationFeeDetail = rl.ToList<ReservationFeeDetailModel>(),
                LocationFee = response
            };
            return result;
        }
        public void ReservationTypeUpdate(ref ReservationTypeSaveInputModel model)
        {
            var sp = new StoredProc<ReservationTypeSaveInputModel>().HasName("[sp.ReservationType.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void ReservationBookAndPayUpdateV2(ref ReservationModelV4 input)
        {
            var sp = new StoredProc<ReservationModelV4>().HasName("[sp.Reservation.Update_V4]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public void ModifyReservation(ref ReservationModificationModel inputModel)
        {
            var sp = new StoredProc<ReservationModificationModel>().HasName("[sp.Reservation.Modify]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }
        public List<ReservationPaymentReportModel> GetReservationPaymentReport(ReservationPaymentReport_InputModel model)
        {
            var sp = new StoredProc<ReservationPaymentReport_InputModel>(typeof(ReservationPaymentReportModel)).HasName("[sp.Report.ReservationPayment]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<ReservationPaymentReportModel>().ToList();
            return data;
        }

        public List<ReservationDetailForNotification> GetReservationDetailForNotification(long reservationId, bool isAutoPay = false)
        {
            var sp = new StoredProc("[sp.Reservation.DetailForNotification]", typeof(ReservationDetailForNotification));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            p[1] = new SqlParameter("@IsAutoPay", isAutoPay);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ReservationDetailForNotification>();
        }
        public ReservationEmailResponseModel GetReservationEmailResponse(long reservationId, bool isGroup = false)
        {
            var sp = new StoredProc("[sp.Reservation.DetailForEmail]", typeof(ReservationEmailModel), typeof(ReservationDetailEmailModel), typeof(ReservationPaymentEmailModel));
            SqlParameter[] p = new SqlParameter[2];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            p[1] = new SqlParameter("@IsGroup", isGroup);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var reservationEmailModel = rl.ToList<ReservationEmailModel>();
            ReservationEmailModel response = null;
            if (reservationEmailModel.Count > 0)
            {
                response = reservationEmailModel[0];
            }

            var reservationPaymentEmailList = rl.ToList<ReservationPaymentEmailModel>();
            ReservationPaymentEmailModel reservationPaymentEmail = null;
            if (reservationPaymentEmailList != null && reservationPaymentEmailList.Count > 0)
            {
                reservationPaymentEmail = reservationPaymentEmailList[0];
            }

            var result = new ReservationEmailResponseModel
            {
                ReservationDetailForEmail = rl.ToList<ReservationDetailEmailModel>(),
                ReservationEmailModel = response,
                ReservationPaymentEmailModel = reservationPaymentEmail
            };

            return result;
        }
        public ReservationEmailResponseModel GetReservationRequestEmailResponse(int requestId)
        {
            var sp = new StoredProc("[sp.ReservationRequest.EmailResponse]", typeof(ReservationEmailModel), typeof(ReservationDetailEmailModel), typeof(ReservationPaymentEmailModel));
            System.Data.SqlClient.SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@RequestId", requestId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var reservationEmailModel = rl.ToList<ReservationEmailModel>();
            ReservationEmailModel response = null;
            if (reservationEmailModel.Count > 0)
            {
                response = reservationEmailModel[0];
            }

            var reservationPaymentEmailList = rl.ToList<ReservationPaymentEmailModel>();
            ReservationPaymentEmailModel reservationPaymentEmail = null;
            if (reservationPaymentEmailList != null && reservationPaymentEmailList.Count > 0)
            {
                reservationPaymentEmail = reservationPaymentEmailList[0];
            }

            var result = new ReservationEmailResponseModel
            {
                ReservationDetailForEmail = rl.ToList<ReservationDetailEmailModel>(),
                ReservationEmailModel = response,
                ReservationPaymentEmailModel = reservationPaymentEmail
            };

            return result;
        }
        public ReservationNotificationResponseModel GetReservationNotificationDetail(ReservationConfirmation26HrGetModel model)
        {
            var sp = new StoredProc("[sp.Reservation.Confirmation26HrForNotification.Get]", typeof(NotificationUserDetailModel),
                typeof(NotificationReservationDetailModel), typeof(NotificationPaymentDetailModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@ReservationId", model.ReservationId);
            p[1] = new SqlParameter("@OrganizationId", model.OrganizationId);
            p[2] = new SqlParameter("@GroupId", model.GroupId);
            p[3] = new SqlParameter("@LocationId", model.LocationId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var notificationUserDetailModel = rl.ToList<NotificationUserDetailModel>();
            NotificationUserDetailModel response = null;
            if (notificationUserDetailModel.Count > 0)
            {
                response = notificationUserDetailModel[0];
            }

            var notificationPaymentDetailList = rl.ToList<NotificationPaymentDetailModel>();
            NotificationPaymentDetailModel notificationPaymentResponse = null;
            if (notificationPaymentDetailList != null && notificationPaymentDetailList.Count > 0)
            {
                notificationPaymentResponse = notificationPaymentDetailList[0];
            }

            var result = new ReservationNotificationResponseModel
            {
                NotificationReservationDetailModel = rl.ToList<NotificationReservationDetailModel>(),
                NotificationUserDetailModel = response,
                NotificationPaymentDetailModel = notificationPaymentResponse
            };

            return result;
        }
        public ReservationNotificationResponseModel GetNotificationResponse(long reservationId, bool isNew = false)
        {
            var sp = new StoredProc("[sp.Reservation.DetailForNotification]", typeof(NotificationUserDetailModel),
                typeof(NotificationReservationDetailModel), typeof(NotificationPaymentDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            p[1] = new SqlParameter("@IsNew", isNew);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            NotificationUserDetailModel userDetailReponse = rl.ToList<NotificationUserDetailModel>().FirstOrDefault();
            NotificationPaymentDetailModel notificationPaymentResponse = rl.ToList<NotificationPaymentDetailModel>().FirstOrDefault();

            var result = new ReservationNotificationResponseModel
            {
                NotificationReservationDetailModel = rl.ToList<NotificationReservationDetailModel>(),
                NotificationUserDetailModel = userDetailReponse,
                NotificationPaymentDetailModel = notificationPaymentResponse
            };

            return result;
        }
        public ReservationNotificationResponseModel GetRequestNotificationResponse(int requestId)
        {
            var sp = new StoredProc("[sp.ReservationRequest.NotificationDetail.Get]", typeof(NotificationUserDetailModel),
                typeof(NotificationReservationDetailModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RequestId", requestId);

            var rl = _ppnStoredProcs.ExecSp(sp, p);

            NotificationUserDetailModel userDetailReponse = rl.ToList<NotificationUserDetailModel>().FirstOrDefault();
            var result = new ReservationNotificationResponseModel
            {
                NotificationReservationDetailModel = rl.ToList<NotificationReservationDetailModel>(),
                NotificationUserDetailModel = userDetailReponse
            };

            return result;
        }
        public void ReservePublicStation(ref ReservePublicStationModel input)
        {
            var sp = new StoredProc<ReservePublicStationModel>().HasName("[sp.ReservePublicStation.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }
        public NotificationPaymentDetailModel ValidateReservation(ref ReservationBookAndPayModelV3 model)
        {
            var sp = new StoredProc<ReservationBookAndPayModelV3>(typeof(NotificationPaymentDetailModel)).HasName("[sp.Reservation.Validation]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var data = rl.ToList<NotificationPaymentDetailModel>().FirstOrDefault();
            return data;
        }
        public ReservationPayableAmountGetModel GetPayableAmount(Int64 reservationId) {
            var sp = new StoredProc("[sp.Reservation.GetPayableAmount]", typeof(ReservationPayableAmountGetModel));
            SqlParameter[] p = new SqlParameter[1];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<ReservationPayableAmountGetModel>().FirstOrDefault();
        }
        public void UpdateReservationPayment(ref ReservationPaymentModelV4 model)
        {
            var sp = new StoredProc<ReservationPaymentModelV4>().HasName("[sp.Reservation.Payment.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void RollBackReservation(long reservationId)
        {
            var sp = new StoredProc("[sp.Reservation.RollBack]");
            SqlParameter[] p = new SqlParameter[1];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            _ppnStoredProcs.ExecSp(sp, p);
        }

        public void PaymentSettlementUpdate(ref PaymentSettlementModel inputModel)
        {
            var sp = new StoredProc<PaymentSettlementModel>().HasName("[sp.PaymentSettlement.Update]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void RefundReservation(ref ReservationRefundModel inputModel)
        {
            var sp = new StoredProc<ReservationRefundModel>().HasName("[sp.Reservation.Refund]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public void RefundReservationPayment(ref ReservationRefundPayment_SpInputModel inputModel)
        {
            var sp = new StoredProc<ReservationRefundPayment_SpInputModel>().HasName("[sp.ReservationPayment.Refund]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public ReservationRefundDetailCheck_SpOutputModel ReservationRefundDetailCheck(ref ReservationRefundCheck_SpInputModel input)
        {
            var sp = new StoredProc<ReservationRefundCheck_SpInputModel>(typeof(ReservationDetailCheckModel), typeof(ReservationSummaryCheckModel)).HasName("[sp.ReservationRefund.CheckDtl]");
            var result = _ppnStoredProcs.ExecSp(sp, input);

            var reservationDetailModel = result.ToList<ReservationDetailCheckModel>();
            var reservationSummary = result.ToList<ReservationSummaryCheckModel>().FirstOrDefault();

            var outputModel = new ReservationRefundDetailCheck_SpOutputModel
            {
                ReservationDetailCheckModel = reservationDetailModel,
                ReservationSummaryCheckModel = reservationSummary
            };

            return outputModel;
        }

        public void ReservationCancelRollBack(Int64 reservationId, bool isGroupRefund, string paymentGuid)
        {
            var sp = new StoredProc("[sp.ReservationCancel.Rollback]");
            SqlParameter[] p = new SqlParameter[3];
            p[0] = new SqlParameter("@ReservationId", reservationId);
            p[1] = new SqlParameter("@SeriesCancel", isGroupRefund);
            p[2] = new SqlParameter("@PaymentGuid", paymentGuid);

            _ppnStoredProcs.ExecSp(sp, p);
        }

        public void CancelAndRefundReservationPayment(ref ReservationRefundPayment_SpInputModel inputModel)
        {
            var sp = new StoredProc<ReservationRefundPayment_SpInputModel>().HasName("[sp.Reservation.CancelAndRefund]");
            _ppnStoredProcs.ExecSp(sp, inputModel);
        }

        public List<NotificationCoachGetListModel> GetReservationNotificationReceiverList(ReservationNotification_SpInputModel input)
        {
            var sp = new StoredProc("[sp.ReservationNotification.GetReceiverListByCode]", typeof(NotificationCoachGetListModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@NotificationCode", input.NotificationCode);
            p[1] = new SqlParameter("@OrganizationId", input.OrganizationId);
            p[2] = new SqlParameter("@ForAdmin", input.ForAdmin);
            p[3] = new SqlParameter("@ReservationId", input.ReservationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<NotificationCoachGetListModel>().ToList();
            return data;
        }

        public NotifEmailUsers GetOrgAdminsForNotifAndEmail(string code, bool forAdmin, int orgId, Int64 reservationId)
        {
            ReservationNotification_SpInputModel reservationNotificationInput = new ReservationNotification_SpInputModel();
            reservationNotificationInput.ForAdmin = forAdmin;
            reservationNotificationInput.OrganizationId = orgId;
            reservationNotificationInput.NotificationCode = code;
            reservationNotificationInput.ReservationId = reservationId;
            var adminUserIds = this.GetReservationNotificationReceiverList(reservationNotificationInput);

            NotifEmailUsers users = new NotifEmailUsers()
            {
                UserListForNotif = adminUserIds.Where(x => x.BlockPushNotification == false).Select(x => new OrgAdminUserId()
                {
                    AdminUserId = x.UserId,
                    FullName = x.FullName,
                    Email = x.UserEmail
                }).ToList(),
                UserListForEmail = adminUserIds.Where(x => x.BlockEmail == false).Select(x => new OrgAdminUserId()
                {
                    AdminUserId = x.UserId,
                    FullName = x.FullName,
                    Email = x.UserEmail
                }).ToList()
            };

            return users;
        }
    }
}
