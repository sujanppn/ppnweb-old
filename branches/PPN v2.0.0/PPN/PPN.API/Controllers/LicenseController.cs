using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using Elmah;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.License;
using PPN.API.ViewModelService;
using PPN.Service.Common;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/License")]
    public class LicenseController : ApiController
    {
        private readonly ILicenseViewModelService _licenseViewModelService;
        private readonly IBillPaymentViewModelService _billPaymentViewModelService;
        private readonly ICommonService _commonService;
        public LicenseController(ILicenseViewModelService licenseViewModelService, IBillPaymentViewModelService billPaymentViewModelService, ICommonService commonService)
        {
            _licenseViewModelService = licenseViewModelService;
            _billPaymentViewModelService = billPaymentViewModelService;
            _commonService = commonService;
        }

        //OrganizationActiveLicense
        /// <summary>
        /// Get organization with Active license
        /// </summary>
        /// <param name="orgId">Organization Id</param>
        /// <param name="roleCheck">If the user has a professional/enterprise license but
        /// the license is expired, the license is downgraded to basic. To implement this logic 
        /// this parameter was added.</param>
        /// <returns>HttpResponseMessage</returns>
        [HttpGet]
        [Route("OrganizationActiveLicense/{orgId}/{roleCheck?}")]
        public async Task<HttpResponseMessage> OrganizationActiveLicense(int orgId, bool roleCheck = false)
        {
            // If any org latest license bill does not get paid even after 5 autopayment tries, then this flag will return true
            // and in such case, we restrict coaches from using that organization until bill is paid by owner.
            bool shouldBeSuspended = false;
            var results = _licenseViewModelService.OrganizationActiveLicenseGet(orgId, ref shouldBeSuspended, roleCheck);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("GetOrgLicenseBill")]
        public async Task<HttpResponseMessage> GetOrgLicenseBill([FromUri]OrgLicenseBillGetInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _licenseViewModelService.GetOrgLicenseBill(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgLicenseBillInvoiceDetail/{id}")]
        public async Task<HttpResponseMessage> OrgLicenseBillInvoiceDetail(int id)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var results = _licenseViewModelService.OrgLicenseBillInvoiceDetail(id);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        // [AllowAnonymous]
        [HttpGet]
        [Route("OrgLicenseBillInvoiceDownload/{id}")]
        public HttpResponseMessage OrgLicenseBillInvoiceDownload(int id)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _licenseViewModelService.OrgLicenseBillInvoiceDownload(id);
            return results;
            //if (!results.IsError)
            //    return Request.CreateResponse(HttpStatusCode.OK, results);
            //return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpGet]
        [Route("OrgLicensePaymentGet")]
        public async Task<HttpResponseMessage> OrgLicensePaymentGet([FromUri]OrgLicensePaymentGetInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            Validate(model);
            var results = _licenseViewModelService.GetOrgLicensePayment(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [AllowAnonymous]
        [HttpGet]
        [Route("GetLicenseType/{userType}/{organizationId?}")]
        public async Task<HttpResponseMessage> GetLicenseType(string userType, int organizationId = 0)
        {
            var results = _licenseViewModelService.GetLicenseType(userType, organizationId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        //[AllowAnonymous]
        //[HttpGet]
        //[Route("GetLicenseType")]
        //public async Task<HttpResponseMessage> GetLicenseType([FromUri]GetLicenseTypeFromUri model )
        //{
        //    var results = _licenseViewModelService.GetLicenseType(model.userType);
        //    if (!results.IsError)
        //        return Request.CreateResponse(HttpStatusCode.OK, results);
        //    return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        //}



        [AllowAnonymous]
        [HttpGet]
        [Route("GetPPNPackage")]
        public async Task<HttpResponseMessage> GetPPNPackage()
        {
            var results = _licenseViewModelService.PPNPackageGet();
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }


        [HttpPost]
        [Route("SaveOrgLicenseWithPackage")]
        public async Task<HttpResponseMessage> SaveOrgLicenseWithPackage(OrganizationLicenseSetupWizardViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }


            // TryValidateModel(model);

            var response = _licenseViewModelService.SaveOrgLicenseWithPackage(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("OrgLicensePackageChangeNextBillPrview")]
        public async Task<HttpResponseMessage> OrgLicensePackageChangeNextBillPrview([FromUri] OrgLicenseNextBillPrviewInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _licenseViewModelService.OrgLicenseNextBillPrview(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("OrgLicensePackageChangeUpgradePayment")]
        public async Task<HttpResponseMessage> OrgLicensePackageChangeUpgradePayment(OrgLicenseUpgradePaymentInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _licenseViewModelService.OrgLicenseChangeUpgradePayment(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpPost]
        [Route("OrgLicenseBillPayment")]
        public async Task<HttpResponseMessage> OrgLicenseBillPayment(OrgLicenseBillPaymentInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _licenseViewModelService.OrgLicenseBillPayment(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpPost]
        [Route("PlayerLicenseAdd")]
        public async Task<HttpResponseMessage> PlayerLicenseAdd(PlayerLicenseAddViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _licenseViewModelService.PlayerLicenseAdd(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }
        //Payment 

        [HttpPost]
        [Route("BillPaymentUpdate")]
        public async Task<HttpResponseMessage> BillPaymentUpdate(OrgLicensePaymentCardInputViewModel model)
        {
            if (model != null)
            {
                if (!CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }

            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            var response = _billPaymentViewModelService.OrgLicensePaymentUpdate(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("GetOrgActivePlayerCount/{orgId}")]
        public async Task<HttpResponseMessage> GetOrgActivePlayerCount(int orgId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _licenseViewModelService.OrgActivePlayerCountGet(orgId);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }


        [HttpPost]
        [Route("CardNumberUpdate")]
        public async Task<HttpResponseMessage> CardNumberUpdate(CreditCardNumberInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (model != null)
            {
                if (!CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }

            model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            var response = _billPaymentViewModelService.CreditCardNumberUpdate(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("OrgCardNumberUpdate")]
        public async Task<HttpResponseMessage> OrgCardNumberUpdate(CreditCardNumberInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            if (model != null)
            {
                if (!CreditCardUtility.IsValidNumber(model.CreditCardNumber))
                    ModelState.AddModelError("CreditCardNumber", "Invalid Credit Card Number");
            }

            model.CardType = CreditCardUtility.GetCardTypeFromNumber(model.CreditCardNumber).ToString();
            var response = _billPaymentViewModelService.OrgCreditCardNumberUpdate(model);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("SetOrgCardNumberAsPrimary/{cardId}")]
        public async Task<HttpResponseMessage> SetOrgCardNumberAsPrimary(int cardId)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var response = _billPaymentViewModelService.SetOrgCardNumberAsPrimary(cardId);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("CardNumberGet")]
        public async Task<HttpResponseMessage> CardNumberGet([FromUri] int? userId = 0)
        {
            var response = _billPaymentViewModelService.CreditCardNumberGetMasked(userId);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpGet]
        [Route("OrgCardNumberGet/{orgId}/{showPrimaryOnly?}")]
        public async Task<HttpResponseMessage> OrgCardNumberGet(int orgId, bool showPrimaryOnly = true)
        {
            var response = _billPaymentViewModelService.OrgCreditCardNumberGetMasked(orgId, showPrimaryOnly);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpDelete]
        [Route("CardNumberDelete/{id}/{userId?}")]
        public async Task<HttpResponseMessage> CardNumberDelete(int id, int? userId = 0)
        {
            if (id < 1)
            {
                ModelState.AddModelError("CreditCard", "Invalid Credit Card");
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var response = _billPaymentViewModelService.CreditCardNumberDelete(id, userId);
            if (response.IsError == false)
            {
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        }

        [HttpPost]
        [Route("AssignLicenseToPlayer")]
        public async Task<HttpResponseMessage> AssignLicenseToPlayer(AssignLicenseToPlayerViewModel model)
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _licenseViewModelService.AssignLicenseToPlayer(model);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                var errorModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("PlayerLicenseGet")]
        public async Task<HttpResponseMessage> PlayerLicenseGet()
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _licenseViewModelService.PlayerLicenseGet();
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                var errorModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpPost]
        [Route("LinkLicenseToOrganization")]
        public async Task<HttpResponseMessage> LinkLicenseToOrganization(LinkLicenseToOrganizationViewModel model)
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _licenseViewModelService.LinkLicenseToOrganization(model);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                var errorModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("CancelLicense/{playerLicenseId}")]
        public async Task<HttpResponseMessage> CancelLicense(int playerLicenseId)
        {
            var _response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            try
            {
                _response = _licenseViewModelService.CancelLicense(playerLicenseId);
                if (!_response.IsError)
                    return Request.CreateResponse(HttpStatusCode.OK, _response);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

                var errorModel = new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue() { Key = "", Value = CommonHelper.ExceptionMessage() } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
            return Request.CreateResponse(HttpStatusCode.BadRequest, _response);
        }

        [HttpGet]
        [Route("GetPlayerListHavingLicense")]
        public async Task<HttpResponseMessage> GetPlayerListHavingLicense([FromUri] PlyerHaveLicenseGetViewModel model)
        {
            var results = _licenseViewModelService.GetPlayerListHavingLicense(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        /// <summary>
        /// Cancel License
        /// </summary>
        /// <param name="licenseId">License Id</param>
        /// <returns>boolean</returns>
        [HttpDelete]
        [Route("CancelOrgLicense/{licenseId}")]
        public HttpResponseMessage CancelOrgLicense(int? licenseId)
        {
            CommonResponseModel _response = new CommonResponseModel();
            if (licenseId == null || licenseId == 0)
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "License not found!!!" });
                ModelState.AddModelError("", "License not found");
                Request.CreateResponse(HttpStatusCode.BadRequest, _response);
            }
            _response = _licenseViewModelService.CancelOrgLicense(licenseId.Value, false);

            if (_response.IsError == true)
            {
                _response.Message.Add(new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() });
                Request.CreateResponse(HttpStatusCode.BadRequest, _response);
            }

            return Request.CreateResponse(HttpStatusCode.OK, _response);
        }
    }
}
