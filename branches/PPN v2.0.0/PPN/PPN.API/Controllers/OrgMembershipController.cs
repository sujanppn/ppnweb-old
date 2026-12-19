using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System;

namespace PPN.API.Controllers
{
    //   [Authorize(Roles = "Coach")]

    [Authorize]
    [RoutePrefix("api/OrgMembership")]
    public class OrgMembershipController : ApiController
    {
        private readonly IOrgMembershipViewModelService _orgMembershipViewModelService;
        public OrgMembershipController(IOrgMembershipViewModelService orgMembershipViewModelService)
        {
            _orgMembershipViewModelService = orgMembershipViewModelService;
        }

        [HttpGet]
        [Route("OrgMemberShipFeeCategoryGet")]
        public async Task<HttpResponseMessage> OrgMemberShipFeeCategoryGet([FromUri] OrgMemberShipFeeCategoryGetInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _orgMembershipViewModelService.GetOrgMemberShipFeeCategory(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("OrgMemberShipFeeCategoryGetV2")]
        public async Task<HttpResponseMessage> OrgMemberShipFeeCategoryGetV2([FromUri] OrgMemberShipFeeCategoryGetInputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _orgMembershipViewModelService.GetOrgMemberShipFeeCategoryV2(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpPost]
        [Route("OrgMemberShipFeeCategoryUpdate")]
        public async Task<HttpResponseMessage> OrgMemberShipFeeCategoryUpdate(OrgMemberShipFeeCategoryInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (model.HasFixedBillingDay && !(model.MonthDayToBill > 0))
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Billing day is required." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _orgMembershipViewModelService.UpdateOrgMemberShipFeeCategory(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("OrgMemberShipFeeCategoryDelete/{orgMemberShipFeeCategoryId}")]
        public async Task<HttpResponseMessage> OrgMemberShipFeeCategoryUpdate(int orgMemberShipFeeCategoryId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgMembershipViewModelService.DeleteOrgMemberShipFeeCategory(orgMemberShipFeeCategoryId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgMembershipRegistrationSave")]
        public async Task<HttpResponseMessage> OrgMembershipRegistrationSave(OrgMembershipRegistration_InputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _orgMembershipViewModelService.OrgMembershipRegistrationSave(model);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetOrgMembershipList")]
        public async Task<HttpResponseMessage> GetOrgMembershipList([FromUri] OrgMemberGet_InputViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 50;

            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _orgMembershipViewModelService.GetOrgMemberList(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("OrgMembershipLookup")]
        public async Task<HttpResponseMessage> OrgMembershipLookup([FromUri] int? UserId = 0)
        {
            var resultsdata = _orgMembershipViewModelService.OrgMembershipLookupByUser(UserId);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpDelete]
        [Route("OrgMembershipDelete/{membershipRegistrationId}")]
        public async Task<HttpResponseMessage> OrgMembershipDelete(int membershipRegistrationId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgMembershipViewModelService.DeleteOrgMembership(membershipRegistrationId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgMembershipSuspend")]
        public async Task<HttpResponseMessage> OrgMembershipSuspend(OrgMembershipSuspend_ViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            if (model.OrgMembershipRegistrationId == null || model.OrgMembershipRegistrationId == 0 || model.IsSuspended == null)
            {
                var data = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _orgMembershipViewModelService.SuspendOrgMembership(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgMembershipCreditCardPaymentPlayer")]
        public async Task<HttpResponseMessage> OrgMembershipCreditCardPaymentPlayer(OrgMembershipPayment_InputViewModel model)
        {
            if (model != null)
            {
                if (!CommonHelper.NotNullGreaterThanZero(model.CardId) && !CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }
            if (model == null || !ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (!CommonHelper.NotNullGreaterThanZero(model.CardId))
                model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            // OrgMembershipPaymentSuccessModel orgMembershipPaymentSuccessModel;
            var results = _orgMembershipViewModelService.OrgMembershipCreditCardPayment(model);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgMembershipCreditCardPartialPaymentPlayer")]
        public async Task<HttpResponseMessage> OrgMembershipCreditCardPartialPaymentPlayer(OrgMembershipPartialPayment_InputViewModel model)
        {
            if (model != null)
            {
                if (!CommonHelper.NotNullGreaterThanZero(model.CardId) && !CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }
            if (model == null || !ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (!CommonHelper.NotNullGreaterThanZero(model.CardId))
                model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            // OrgMembershipPaymentSuccessModel orgMembershipPaymentSuccessModel;
            var results = _orgMembershipViewModelService.OrgMembershipCreditCardPaymentPartial(model);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpPost]
        [Route("OrgMembershipCashCheckPaymentPlayer")]
        public async Task<HttpResponseMessage> OrgMembershipCashCheckPaymentPlayer(OrgMembershipCashCheckPayment_InputViewModel model)
        {

            var results = _orgMembershipViewModelService.OrgMembershipCashCheckPayment(model);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpPost]
        [Route("OrgMembershipCashCheckPaymentPlayerV2")]
        public async Task<HttpResponseMessage> OrgMembershipCashCheckPaymentPlayerV2(OrgMembershipCashCheckPaymentPartialViewModel model)
        {
            var results = _orgMembershipViewModelService.OrgMembershipCashCheckPaymentV2(model);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgMembershipPaidDetails/{orgMembershipBillId}")]
        public async Task<HttpResponseMessage> OrgMembershipPaidDetails(int orgMembershipBillId)
        {
            var results = _orgMembershipViewModelService.OrgMembershipPaidDetailsGet(orgMembershipBillId);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgMembershipPaidDetailsUnverified/{orgMembershipBillId}/{getfor}")]
        public async Task<HttpResponseMessage> OrgMembershipPaidDetailsUnverified(int orgMembershipBillId,string getFor)
        {
            var results = _orgMembershipViewModelService.OrgMembershipPaidDetailsGet(orgMembershipBillId,getFor);
            if (!results.IsError)
            {
                return Request.CreateResponse(HttpStatusCode.OK, results);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetActiveOrgMembershipDetailByUser")]
        public async Task<HttpResponseMessage> GetActiveOrgMembershipDetailByUser([FromUri]int orgId, [FromUri]int userId)
        {
            var model = new GetOrgMemberDetailInputViewModel { OrganizationId = orgId, UserId = userId };
            var resultsdata = _orgMembershipViewModelService.GetOrgMemberDetail(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        [HttpGet]
        [Route("GetOrgMembershipDetailById")]
        public async Task<HttpResponseMessage> GetOrgMembershipDetailById([FromUri]int orgMembershipRegistrationId)
        {
            var model = new GetOrgMemberDetailInputViewModel { OrgMembershipRegistrationId = orgMembershipRegistrationId };
            var resultsdata = _orgMembershipViewModelService.GetOrgMemberDetail(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [Route("OrgMembershipPaymentRefund")]
        public async Task<HttpResponseMessage> OrgMembershipPaymentRefund(OrgMembershipPaymentRefundInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipPaymentRefund(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }
        [HttpPost]
        [Route("OrgMemberShipCancel")]
        public async Task<HttpResponseMessage> OrgMemberShipCancel(OrgMemberShipCancelInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgMembershipViewModelService.OrgMemberShipCancel(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgMemberShipUpdateInvoiceDate")]
        public async Task<HttpResponseMessage> OrgMemberShipUpdateInvoiceDate(OrgMemberShipInvoiceDateUpdateInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _orgMembershipViewModelService.OrgMemberShipUpdateInvoiceDate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgMemberShipResume/{orgMembershipRegistrationId}")]
        public async Task<HttpResponseMessage> OrgMemberShipResume(int orgMembershipRegistrationId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgMembershipViewModelService.OrgMemberShipResume(orgMembershipRegistrationId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpPost]
        [Route("PendingBillPaymentProcess")]
        public async Task<HttpResponseMessage> PendingBillPaymentProcess(PendingMembershipPaymentProcessModel model)
        {
            var results = _orgMembershipViewModelService.PendingBillPaymentProcess(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("PendingBillPaymentProcessCashCheck")]
        public async Task<HttpResponseMessage> PendingBillPaymentProcessCashCheck(PendingMembershipPaymentProcessModel model)
        {
            var results = _orgMembershipViewModelService.PendingBillPaymentProcess_CashCheck(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgMembershipBillPlayer")]
        public async Task<HttpResponseMessage> OrgMembershipBillPlayer([FromUri] OrgMembershipBillGetInputModelPlayer model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipBillGetPlayer(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpGet]
        [Route("OrgMembershipBillPlayerV2")]
        public async Task<HttpResponseMessage> OrgMembershipBillPlayerV2([FromUri] OrgMembershipBillGetInputModelPlayer_Partial model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipBillGetPlayerV2(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpGet]
        [Route("OrgMembershipUnverifiedPaymentsCancel/{orgMembershipPaymentId}")]
        public async Task<HttpResponseMessage> OrgMembershipUnverifiedPaymentsCancel(int orgMembershipPaymentId)
        {
            var response = _orgMembershipViewModelService.OrgMembershipUnverifiedPaymentCancel(orgMembershipPaymentId);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("OrgMembershipBillCoach")]
        public async Task<HttpResponseMessage> OrgMembershipBillCoach([FromUri] OrgMembershipBillGetInputModelCoach model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipBillGetCoach(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpGet]
        [Route("OrgMembershipBillCoachV2")]
        public async Task<HttpResponseMessage> OrgMembershipBillCoachV2([FromUri] OrgMembershipBillGetInputModelCoachPartial model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipBillGetCoachV2(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("CashCheckMembershipPaymentCoach")]
        public async Task<HttpResponseMessage> CashCheckMembershipPaymentCoach(CashChequePaymentByCoachModel modelData)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.CashCheckPaymentByCoach(modelData);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("CashCheckMembershipPaymentCoachV2")]
        public async Task<HttpResponseMessage> CashCheckMembershipPaymentCoachV2(CashChequePaymentByCoachModelV2 modelData)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.CashCheckPaymentByCoachV2(modelData);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

       
        //[HttpPost]
        //[AllowAnonymous]
        //[Route("CashCheckMembershipPaymentEmailNotifyTempCoachV2")]
        //public async Task<HttpResponseMessage> CashCheckMembershipPaymentEmailNotifyTempCoachV2(CashChequePaymentByCoachTempModelV2 modelData)
        //{
        //    if (!ModelState.IsValid)
        //    {
        //        var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, data);
        //    }
        //    var response = _orgMembershipViewModelService.CashCheckPaymentEmailNotifyTempCoachV2(modelData.OrgMembershipPaymentId, modelData.OrgMembershipBillId);
        //    if (response.IsError == false)
        //    {
        //        return Request.CreateResponse(HttpStatusCode.OK, response);
        //    }
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        //}

        [HttpGet]
        [Route("GetPlayerOrgMembershipList/{userId}")]
        public async Task<HttpResponseMessage> GetPlayerOrgMembershipList(int userId)
        {
            var resultsdata = _orgMembershipViewModelService.PlayerOrgMembershipList(userId);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);

            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpDelete]
        [Route("DeleteMembershipBill/{billId}")]
        public async Task<HttpResponseMessage> DeleteMembershipBill(int billId)
        {
            //var list = new List<int>();
            //if (billIds != "NULL")
            //{
            //    string[] stringArray = billIds.Split(',');
            //    foreach (var item in stringArray)
            //    {
            //        list.Add(Convert.ToInt32(item));
            //    }
            //}
            var resultsdata = _orgMembershipViewModelService.DeleteMembershipBills(billId);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpPost]
        [Route("{UpdateOrgMembershipBill}")]
        public async Task<HttpResponseMessage> UpdateOrgMembershipBill(OrgMembershipBillUpdateModel model)
        {
            CommonResponseModel returnModel = new CommonResponseModel();
            if (model.DiscountAmt < 0)
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Discount amount cannot be negative." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }
            if (model.Remarks == null || model.Remarks == "")
            {
                returnModel.IsError = true;
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Remarks is required." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returnModel);
            }
            var resultsdata = _orgMembershipViewModelService.UpdateMembershipBills(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }



        [HttpPost]
        [Route("OrgMembershipPaymentSettingUpdate")]
        public async Task<HttpResponseMessage> OrgMembershipPaymentSettingUpdate(OrgMembershipPaymentSettingUpdateModel modelData)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipPaymentSettingUpdate(modelData);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("OrgMembershipPaymentSettingGet")]
        public async Task<HttpResponseMessage> OrgMembershipPaymentSettingGet([FromUri] OrgMembershipPaymentSettingGetModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipPaymentSettingGet(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpPost]
        [Route("OrgMembershipGenerateBill")]
        public async Task<HttpResponseMessage> OrgMembershipGenerateBill(OrgMembershipBGManualViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _orgMembershipViewModelService.OrgMembershipManualBillCreate(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


    }
}
