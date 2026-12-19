using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Reservation;
using System.Collections.Generic;

namespace PPN.Service.Payment
{
    public interface IBillPaymentService
    {
        void CardNumberUpdate(ref CardNumber_UpdateInput model);
        void OrgCardNumberUpdate(ref OrgCardNumber_UpdateInput model);
        void SetOrgCardNumberPrimary(ref OrgCardNumber_UpdateInput model);
        CardNumberModel GetCardNumber(ref CardNumber_GetInput model);
        List<CardNumberModel> GetOrgCardNumber(ref OrgCardNumber_GetInput model);
        void OrgLicensePaymentUpdate(ref OrgLicensePaymentInput model);
        void OrgLicensePaymentFailureUpdate(ref OrgLicenseUpdateOnPaymentFailureInput model);
        BillPaymentCardDetailModel OrgLicenseBillPaymentCardDetail(int billPaymentId = 0, string paymentGuid = "");
        BillPaymentCardDetailModel EventPaymentCardDetail(int eventPaymentId = 0, string paymentGuid = "");
      
        void EventPaymentUpdateCashChequeByCoach(ref EventPaymentCashChequeInput model);

        void MemberPaymentUpdateCashChequeByCoach(ref MemberPaymentCashChequeInput model);

        void EventPaymentUpdate(ref EventPaymentInput model);
        void EventPaymentUpdate(ref MultipleEventPaymentInput model);

        void EventPaymentRefundCheck(int? eventPaymentId , string paymentGuid , out string msgType , out string msgText);
        void EventPaymentRefund(ref EventPaymentRefundInput model);
        void OrgLicensePaymentRefund(ref OrgLicensePaymentRefundInput model);
        void EventCashPaymentCancel(string paymentGuid, int requestingUserId, Int64? eventMetaId, out string msgType, out string msgText);

        void MembershipCashPaymentCancel(string paymentGuid, int requestingUserId, Int64? orgMembershipPaymentId, out string msgType, out string msgText);


        EventRefundNotificationModel GetDetailForEventRefundNotification(int? eventPaymentId, string paymentGuid);

        OrgLicenseRefundNotificationModel GetDetailForOrgLicenseRefundNotification(int? orgLicensePaymentId, string paymentGuid);


        void ReservationPaymentRefundCheck(string paymentGuid, decimal refundAmount, int organizationId, out string msgType, out string msgText);
        BillPaymentCardDetailModel ReservationPaymentCardDetail(string paymentGuid);
    }

    public class BillPaymentService : IBillPaymentService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public BillPaymentService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void CardNumberUpdate(ref CardNumber_UpdateInput model)
        {
            var sp = new StoredProc<CardNumber_UpdateInput>().HasName("[sp.CardNumber.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
        
        public void OrgCardNumberUpdate(ref OrgCardNumber_UpdateInput model)
        {
            var sp = new StoredProc<OrgCardNumber_UpdateInput>().HasName("[sp.OrgCardNumber.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void SetOrgCardNumberPrimary(ref OrgCardNumber_UpdateInput model)
        {
            var sp = new StoredProc<OrgCardNumber_UpdateInput>().HasName("[sp.OrgCardNumber.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public CardNumberModel GetCardNumber(ref CardNumber_GetInput model)
        {
            var sp = new StoredProc<CardNumber_GetInput>(typeof(CardNumberModel)).HasName("[sp.CardNumber.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<CardNumberModel>().FirstOrDefault();
        }

        public List<CardNumberModel> GetOrgCardNumber(ref OrgCardNumber_GetInput model)
        {
            var sp = new StoredProc<OrgCardNumber_GetInput>(typeof(CardNumberModel)).HasName("[sp.OrgCardNumber.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<CardNumberModel>().ToList();
        }

        public void OrgLicensePaymentUpdate(ref OrgLicensePaymentInput model)
        {
            var sp = new StoredProc<OrgLicensePaymentInput>().HasName("[Lc.OrgLicensePayment]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgLicensePaymentFailureUpdate(ref OrgLicenseUpdateOnPaymentFailureInput model)
        {
            var sp = new StoredProc<OrgLicenseUpdateOnPaymentFailureInput>().HasName("[sp.OrgLicenseUpdateOnPaymentFailure]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public BillPaymentCardDetailModel OrgLicenseBillPaymentCardDetail(int billPaymentId = 0, string paymentGuid = "")
        {
            var sp = new StoredProc("[Lc.OrgLicenseBillPayment.CardDetail]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@BillPaymentId", billPaymentId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

        public BillPaymentCardDetailModel EventPaymentCardDetail(int eventPaymentId = 0, string paymentGuid = "")
        {
            var sp = new StoredProc("[Sp.EventPayment.CardDetail]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventPaymentId", eventPaymentId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

        public void EventPaymentUpdateCashChequeByCoach(ref EventPaymentCashChequeInput model)
        {
            var sp = new StoredProc<EventPaymentCashChequeInput>().HasName("[Sp.EventPayment.CashChequeUpdate]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void MemberPaymentUpdateCashChequeByCoach(ref MemberPaymentCashChequeInput model)
        {
            var sp = new StoredProc<MemberPaymentCashChequeInput>().HasName("[Sp.OrgMembershipPayment.CashChequeUpdate]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void EventPaymentUpdate(ref EventPaymentInput model)
        {
            var sp = new StoredProc<EventPaymentInput>().HasName("[Lc.EventPayment]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void EventPaymentUpdate(ref MultipleEventPaymentInput model)
        {
            var sp = new StoredProc<MultipleEventPaymentInput>().HasName("[Lc.MultipleEventPayment]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void EventPaymentRefundCheck(int? eventPaymentId, string paymentGuid, out string msgType, out string msgText)
        {
            var sp = new StoredProc("[Sp.EventPaymentRefund.Check]");
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@EventPaymentId", eventPaymentId??0);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 50) { Direction = ParameterDirection.Output };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
        }

        public void EventPaymentRefund(ref EventPaymentRefundInput model)
        {
            var sp = new StoredProc<EventPaymentRefundInput>().HasName("[Sp.EventPayment.RefundUpdate]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void OrgLicensePaymentRefund(ref OrgLicensePaymentRefundInput model)
        {
            var sp = new StoredProc<OrgLicensePaymentRefundInput>().HasName("[Sp.OrgLicense.Refund]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public void EventCashPaymentCancel(string paymentGuid, int requestingUserId, Int64? eventMetaId, out string msgType, out string msgText)
        {
            var sp = new StoredProc("[CashPaymentCancel]");
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@EventPaymentId", 0);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@EventMetaId", eventMetaId ?? 0);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 50) { Direction = ParameterDirection.Output };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            msgType = p[4].Value.ToString();
            msgText = p[5].Value.ToString();
        }

        public void MembershipCashPaymentCancel(string paymentGuid, int requestingUserId, Int64? orgMembershipPaymentId, out string msgType, out string msgText)
        {
            var sp = new StoredProc("[CashPaymentCancel.OrgMembershipPayment]");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrgMembershipPaymentId", orgMembershipPaymentId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 50) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public EventRefundNotificationModel GetDetailForEventRefundNotification(int? eventPaymentId, string paymentGuid)
        {
            var sp = new StoredProc("[sp.EventMeta.RefundDetail.Get]", typeof(EventRefundNotificationModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventPaymentId", eventPaymentId);
            p[1] = new SqlParameter("@PaymentGuid", paymentGuid);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<EventRefundNotificationModel>().FirstOrDefault();
            return data;
        }

        public OrgLicenseRefundNotificationModel GetDetailForOrgLicenseRefundNotification(int? orgLicensePaymentId, string paymentGuid)
        {
            var sp = new StoredProc("[sp.OrgLicense.RefundDetail.Get]", typeof(OrgLicenseRefundNotificationModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrgLicensePaymentId", orgLicensePaymentId);
            p[1] = new SqlParameter("@PaymentGuid", paymentGuid);

            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgLicenseRefundNotificationModel>().FirstOrDefault();
            return data;
        }


        public void ReservationPaymentRefundCheck(string paymentGuid, decimal refundAmount, int organizationId, out string msgType, out string msgText)
        {
            var sp = new StoredProc("[sp.ReservationPaymentRefund.Check]");
            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@PaymentGUID", paymentGuid);
            p[2] = new SqlParameter("@RefundAmount", refundAmount); 
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 50) { Direction = ParameterDirection.Output };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 500) { Direction = ParameterDirection.Output };
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
        }

        public BillPaymentCardDetailModel ReservationPaymentCardDetail(string paymentGuid)
        {
            var sp = new StoredProc("[sp.ReservationPayment.CardDetail]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@PaymentGUID", paymentGuid);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

    }
}
