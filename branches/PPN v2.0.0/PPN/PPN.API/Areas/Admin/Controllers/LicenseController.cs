using Elmah;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models.Kendoui;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.ViewModel;
using PPN.API.ViewModel.License;
using PPN.API.ViewModelService;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Service.License;
using PPN.Service.Lookups;
using PPN.Service.Payment;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web.Mvc;
using PPN.API.ViewModelService.Notification;

namespace PPN.API.Areas.Admin.Controllers
{
    /// <summary>
    /// LicenseController
    /// </summary>
    [Authorize(Users = "admin")]
    public class LicenseController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly ILicenseService _licenseService;
        private readonly ILicenseTypeService _licenseTypeService;
        private readonly CustomUserManager _userManager;
        private readonly IBillPaymentService _billPaymentService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly AuthorizeNetPaymentProcessorV2 _authorizeNetPaymentProcessorV2;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;
        private readonly ILicenseViewModelService _licenseViewModelService;
        //private readonly ICommonService _commonService;

        private UserInfo _user;

        /// <summary>
        /// Constructor
        /// </summary>
        /// <param name="unitOfWorkAsync"></param>
        /// <param name="licenseService"></param>
        /// <param name="licenseTypeService"></param>
        /// <param name="licenseSubTypeService"></param>
        public LicenseController(IUnitOfWorkAsync unitOfWorkAsync, ILicenseService licenseService, ILicenseTypeService licenseTypeService,
            IBillPaymentService billPaymentService, IOrganizationInfoService organizationInfoService, //ICommonService commonService,
            ILicenseViewModelService licensceViewModelService, ILicenseNotificationViewModelService licenseNotificationViewModelService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _licenseService = licenseService;
            _licenseTypeService = licenseTypeService;
            _userManager = Startup.UserManagerFactory();
            _billPaymentService = billPaymentService;
            _organizationInfoService = organizationInfoService;
            _licenseViewModelService = licensceViewModelService;
            _authorizeNetPaymentProcessorV2 = new AuthorizeNetPaymentProcessorV2();
            _licenseNotificationViewModelService = licenseNotificationViewModelService;
            //_commonService = commonService;
        }
        /// <summary>
        /// LicenseTypeList
        /// </summary>
        /// <returns></returns>
        public IEnumerable<LicenseType> LicenseTypeList()
        {
            var list = _licenseTypeService.Query().Select();
            return list.ToList();
        }

        /// <summary>
        /// EditLicenseFeeRange
        /// </summary>
        /// <param name="input"></param>
        /// <returns></returns>
        public ActionResult AddLicenseFeeRange()
        {
            return View();
        }

        #region Suraj
        public ActionResult OrgLicenseList(string orgName = "")
        {
            ViewBag.OrganizationName = orgName;
            var _response = _licenseViewModelService.GetOrgLicenseList(orgName, false);
            var returnModel = (IEnumerable<OrgLicenseListModel>)_response.Data;
            return View(returnModel);
        }

        [HttpPost]
        public ActionResult OrgLicenseList(DataSourceRequest command, OrgLicenseSearchModel model)
        {
            ViewBag.OrganizationName = model.SearchText;
            var _response = _licenseService.GetOrgLicenseListWithPagination(model.SearchText, false, command.Page, command.PageSize);

            var gridModel = new DataSourceResult
            {
                Data = _response,
                Total = _response.TotalCount
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        public ActionResult AddLicense(int orgId)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");
            var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => d.MonthlyFee > 0 && d.YearlyFee > 0).ToList();
            ViewBag.PPNPackages = packages;
            ViewBag.PaymentFrequencyList = new List<SelectListItem>()
            {
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}
            };
            var model = new OrgLicenseUpdateViewModel()
            {
                OrganizationId = orgId,
                PaymentThroughPPN = true
            };
            return View(model);
        }

        [HttpPost]
        public ActionResult Save(OrgLicenseUpdateViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            CommonResponseModel _response = new CommonResponseModel();
            ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");
            var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => d.MonthlyFee > 0 && d.YearlyFee > 0).ToList();
            ViewBag.PPNPackages = packages;
            ViewBag.PaymentFrequencyList = new List<SelectListItem>()
            {
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}
            };
            if (ModelState.IsValid)
            {
                _response = _licenseViewModelService.UpdateLicense(model);
                if (_response.IsError)
                {
                    if (_response.Message.Any())
                    {
                        foreach (var item in _response.Message)
                        {
                            ModelState.AddModelError("", item.Value);
                        }
                    }
                    return View("AddLicense", model);
                }
            }
            else
            {
                //ModelState.AddModelError("", "Unable to update license.");
                return View("AddLicense", model);
            }
            return RedirectToAction("OrgLicenseList");
        }

        public JsonResult GetLicenseType(int licenseTypeId, string paymentFrequency, int numOfPlayers)
        {
            var data = (List<LicenseTypeViewModel>)_licenseViewModelService.GetLicenseType("Coach").Data;
            var firstData = data.FirstOrDefault();
            return Json(new { data = firstData }, JsonRequestBehavior.AllowGet);
        }

        public ActionResult ViewLicenseHistory(int orgId)
        {
            var licenseHistory = _licenseViewModelService.ViewLicenseHistory(orgId).Data;
            return View(licenseHistory);
        }

        public ActionResult GetLicenseFee(int licenseTypeId = 0)
        {
            var data = _licenseViewModelService.GetLicenseFee(licenseTypeId).Data;
            return View(data);
        }

        public ActionResult UpdateLicenseFee(int? licenseTypeId)
        {
            if (licenseTypeId == null)
                return View("Error");

            ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LicensceTypeId == licenseTypeId);
            var data = (IEnumerable<LicenseFee>)_licenseViewModelService.GetLicenseFee(licenseTypeId.Value).Data;
            var firstData = data.FirstOrDefault();
            return View(firstData);
        }

        [HttpPost]
        public ActionResult UpdateLicenseFee(LicenseFee model)
        {
            CommonResponseModel _response = new CommonResponseModel();
            _response = _licenseViewModelService.UpdateLicenseFee(model);
            if (_response.IsError)
            {
                if (_response.Message.Any())
                {
                    foreach (var item in _response.Message)
                    {
                        ModelState.AddModelError("", item.Value);
                    }
                }
                return View(model);
            }

            return RedirectToAction("GetLicenseFee");
        }

        [HttpGet]
        public ViewResult ChangeLicenseType(int orgId)
        {
            //Get advance license details
            bool isTeamLicense = false;
            var model = _licenseViewModelService.GetLicenseDetailByOrgId(orgId, out isTeamLicense);
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            
            var licenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");

           
            if (isTeamLicense == true)
            {
                licenseTypeList = licenseTypeList.Where(u => u.LookupName == "enterprise").ToList();
            }
            else if (isTeamLicense == false)
            {
                licenseTypeList = licenseTypeList.Where(u => u.LookupName != "teamlicense").ToList();
            }
            

            ViewBag.LicenseTypeList = licenseTypeList;

            var licenseTypeData = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");
            try
            {
                ViewBag.LicenseTypeAdvName = licenseTypeData.Where(x => x.LicensceTypeId == ((OrgLicenseWithPackageGetModel)model.Data).OrgAdvLicenseDtlModel.LicenseTypeId).Select(x => x.LicensceTypeName).FirstOrDefault();
            }
            catch (Exception ex)
            {
            }

            var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => (d.MonthlyFee > 0 && d.YearlyFee > 0) || d.LookUpName=="leaguemanagement").ToList();
            ViewBag.PPNPackages = packages;
            ViewBag.PaymentFrequencyList = new List<SelectListItem>()
            {
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}
            };

            ViewBag.IsAdvanceLicense = false;
            return View(model.Data);
        }



        [HttpPost]
        public ActionResult ChangeLicenseType(OrgLicenseWithPackageGetModel model, string licenseUpdate)
        {

            CommonResponseModel _response = new CommonResponseModel();
            bool isUpdateOnly = false;
            if (licenseUpdate == "Update")
            {
                isUpdateOnly = true;
            }

            if (model.OrgLicense.NumberOfPlayers == 0 && string.IsNullOrEmpty(model.OrgLicense.SelectedPackageIds))
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "Please select at least one package or provide number of players." });
            }
            else
            {
                _response = _licenseViewModelService.ChangeLicenseType(model, isUpdateOnly);
            }

            if (_response.IsError)
            {
                if (_response.Message.Any())
                {
                    foreach (var item in _response.Message)
                    {
                        ModelState.AddModelError("", item.Value);
                    }
                }

                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");

                var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => d.MonthlyFee > 0 && d.YearlyFee > 0).ToList();
                ViewBag.PPNPackages = packages;
                ViewBag.PaymentFrequencyList = new List<SelectListItem>(){
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}};
                return View(model);
                //return RedirectToAction("ChangeLicenseType", new { orgId = model.OrgLicense.OrganizationId });
            }

            return RedirectToAction("OrgLicenseList");
        }

        [HttpGet]
        public ViewResult AddAdvanceLicense(int orgId)
        {
            var model = _licenseViewModelService.GetAdvanceLicenseDetailByOrgId(orgId);

            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");

            var licenseTypeData = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");

            try
            {
                ViewBag.LicenseTypeAdvName = licenseTypeData.Where(x => x.LicensceTypeId == ((OrgLicenseWithPackageGetModel)model.Data).OrgAdvLicenseDtlModel.LicenseTypeId).Select(x => x.LicensceTypeName).FirstOrDefault();
            }
            catch (Exception ex)
            {

            }

            var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => d.MonthlyFee > 0 && d.YearlyFee > 0).ToList();
            ViewBag.PPNPackages = packages;

            ViewBag.PaymentFrequencyList = new List<SelectListItem>()
            {
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}
            };
            //var castModel = (OrgLicenseWithPackageGetModel)model.Data;
            //if(castModel.OrgAdvLicenseDtlModel==null || castModel.OrgAdvLicenseDtlModel.OrgLicenseAdvanceId <= 0)
            //{
            //    castModel.OrgAdvLicenseDtlModel.PaymentFrequency = "Monthly";
            //}
            return View(model.Data);
        }

        [HttpPost]
        public ActionResult AddAdvanceLicense(OrgLicenseWithPackageGetModel model, string licenseUpdate)
        {
            CommonResponseModel _response = new CommonResponseModel();
            bool isRenew = false;

            if (model.OrgAdvLicenseDtlModel.OrgLicenseAdvanceId > 0)
            {
                licenseUpdate = "UPDATE";
            }
            else
            {
                licenseUpdate = "ADD";
            }
            
            if (licenseUpdate == "UPDATE")
            {
                isRenew = true;
            }


            if (model.OrgAdvLicenseDtlModel.EffectiveDate == null)
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "Please enter effective date" });
            }

            if (model.OrgAdvLicenseDtlModel.NumberOfPlayers == 0 && string.IsNullOrEmpty(model.OrgAdvLicenseDtlModel.SelectedPackageIds))
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "Please select at least one package or provide number of players." });
            }
            else
            {
                if (_response.IsError != true)
                {
                    _response = _licenseViewModelService.ChangeLicenseTypeAdvance(model, isRenew);
                }
            }

            if (_response.IsError)
            {
                if (_response.Message.Any())
                {
                    foreach (var item in _response.Message)
                    {
                        ModelState.AddModelError("", item.Value);
                    }
                }

                var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
                ViewBag.LicenseTypeList = _licenseService.GetLicenseTypeForDdl().Where(x => x.LookupName.ToLower() != "playerlicense");
                var packages = _organizationInfoService.GetPPNPackage(user.UserId).Where(d => d.MonthlyFee > 0 && d.YearlyFee > 0).ToList();
                ViewBag.PPNPackages = packages;
                ViewBag.PaymentFrequencyList = new List<SelectListItem>(){
                new SelectListItem(){ Text = "Monthly", Value = "Monthly"},
                new SelectListItem(){ Text="Yearly", Value = "Yearly"}};
                return View(model);
                //return RedirectToAction("ChangeLicenseType", new { orgId = model.OrgLicense.OrganizationId });
            }

            return RedirectToAction("OrgLicenseList");
        }

        /// <summary>
        /// Org License Pending Bills.
        /// </summary>
        /// <returns>ViewResult</returns>
        [HttpGet]
        public ViewResult GetLicensePendingBills(string orgName = "")
        {
            ViewBag.OrganizationName = orgName;
            var data = _licenseViewModelService.GetLicensePendingBills(orgName).Data;
            return View(data);
        }

        /// <summary>
        /// Pay a pending bill.
        /// </summary>
        /// <param name="billId">bill id to pay</param>
        /// <returns>View</returns>
        [HttpGet]
        public ViewResult PayAPendingBill(int orgId, int billId)
        {
            var model = new OrgLicensePendingBillPayViewModel()
            {
                BillId = billId,
                OrganizationId = orgId
            };
            return View("PayAPendingBill", model);
        }

        [HttpPost]
        public ActionResult PayBill(OrgLicensePendingBillPayViewModel model)
        {
            if (!ModelState.IsValid)
            {
                ModelState.AddModelError("", "Invalid Model.");
                return View("PayAPendingBill", new { orgId = model.OrganizationId, billId = model.BillId });
            }
            var data = _licenseViewModelService.PayBill(model);
            if (data.IsError)
            {
                ModelState.AddModelError("", data.Message[0].Value);
                return View("PayAPendingBill", model);
            }
            return RedirectToAction("GetLicensePendingBills");
        }

        /// <summary>
        /// List all Paid Bills.
        /// </summary>
        /// <returns>View</returns>
        [HttpGet]
        public ViewResult GetLicensePaidBills()
        {
            var data = _licenseViewModelService.GetLicensePaidBills().Data;
            return View("LicensePaidBills", data);
        }

        [HttpPost]
        public ActionResult GetLicensePaidBills(DataSourceRequest command, OrgLicenseSearchModel model)
        {
            ViewBag.OrganizationName = model.SearchText;
            var _response = _licenseService.GetLicensePaidBillsWithPagination(model, command.Page, command.PageSize);

            var gridModel = new DataSourceResult
            {
                Data = _response,
                Total = _response.TotalCount
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        [HttpGet]
        public ActionResult RefundAmount(decimal paidAmount, int orgLicenseBillId, string paymentGUID, int orgLicensePaymentId, string orgName = "")
        {
            var model = new OrgPaidAmountRefund();
            model.OrganizationName = orgName;
            model.RefundAmount = paidAmount;
            model.OrgLicenseBillId = orgLicenseBillId;
            model.OrgLicensePaymentId = orgLicensePaymentId;
            model.PaymentGUID = paymentGUID;
            return View(model);
        }


        [HttpPost]
        public ActionResult RefundAmount(OrgPaidAmountRefund model)
        {

            BillPaymentCardDetailModel data = _billPaymentService.OrgLicenseBillPaymentCardDetail(Convert.ToInt32(model.OrgLicensePaymentId), model.PaymentGUID);
            var inputmodel = new RefundPaymentRequest
            {
                MaskedCreditCardNumber = data.MaskedCreditCardNumber,
                AuthorizationTransactionCode = data.AuthorizationTransactionCode,
                CaptureTransactionId = data.CaptureTransactionId,
                PaymentGUID = data.OrderGuid,
                AmountToRefund = Convert.ToDecimal(model.RefundAmount)
            };


            //if (data.TotalAmount >= (data.RefundedAmount + model.RefundAmount))
            if (data.TotalAmount >= model.RefundAmount)
            {

                var payment = _authorizeNetPaymentProcessorV2.Refund(inputmodel);
                if (payment.Success)
                {
                    var refundModel = new OrgLicensePaymentRefundInput
                    {
                        PaymentGUID = data.OrderGuid,
                        OrgLicensePaymentId = model.OrgLicensePaymentId,
                        AuthorizationTransactionCode = data.AuthorizationTransactionCode,
                        RefundRemarks = model.RefundRemarks,
                        RefundedAmount = model.RefundAmount,
                        RequestingUserId = CommonHelper.ReqUserId()
                    };
                    _billPaymentService.OrgLicensePaymentRefund(ref refundModel);
                    if (refundModel.MsgType != "OK")
                    {
                        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(refundModel)));
                    }
                    else
                    {

                        //send notification +email
                        var notificationModel = _billPaymentService.GetDetailForOrgLicenseRefundNotification(model.OrgLicensePaymentId, model.PaymentGUID);
                        notificationModel.AdminNotification = true;
                        _licenseNotificationViewModelService.GetDetailForOrgLicenseRefundNotification(notificationModel);

                        return RedirectToAction("GetLicensePaidBills");
                    }

                }
                else
                {
                    if (payment.Errors.Any())
                    {
                        foreach (var error in payment.Errors)
                        {
                            ModelState.AddModelError("", error);
                        }

                    }
                    else
                    {
                        ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                    }
                }
            }
            else
            {
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
            }

            return View(model);
        }

        //[HttpGet]
        //public ViewResult UpdatePaidBill(int id = 2)
        //{
        //    var model = new OrgLicenseUpdatePaidBillViewModel()
        //    {
        //        Id = id
        //    };
        //    return View(model);
        //}

        //[HttpPost]
        //public ActionResult UpdatePaidBill(OrgLicenseUpdatePaidBillViewModel model)
        //{
        //    var data = _licenseViewModelService.UpdatePaidBill(model);
        //    return RedirectToAction("GetLicensePaidBills");
        //}

        /// <summary>
        /// Cancel License
        /// </summary>
        /// <param name="licenseId">License Id</param>
        /// <returns>boolean</returns>
        [HttpPost]
        public bool CancelOrgLicense(int? licenseId)
        {
            CommonResponseModel _response = new CommonResponseModel();
            if (licenseId == null)
            {
                _response.IsError = true;
                _response.Message.Add(new KeyValue() { Key = "", Value = "License not found!!!" });
                ModelState.AddModelError("", "License not found");
                return _response.IsError;
            }
            _response = _licenseViewModelService.CancelOrgLicense(licenseId.Value, true);
            return _response.IsError;
        }

        [HttpGet]
        public ViewResult ExtendTrial(int? licenseId)
        {

            if (licenseId == null)
            {
                return View("Error");
            }

            OrgTrialLicenseExtendViewModel model = new OrgTrialLicenseExtendViewModel()
            {
                LicenseId = licenseId.Value,
                ExtendTillDate = DateTime.UtcNow.Date.AddDays(30)
            };
            return View(model);
        }

        [HttpPost]
        public ActionResult ExtendTrial(OrgTrialLicenseExtendViewModel model)
        {
            CommonResponseModel response = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                //response.IsError = true;
                //response.Message.Add(new KeyValue() { Key = "", Value = "Invalid model." });
                return View(model);
            }
            response = _licenseViewModelService.ExtendTrial(model);
            if (response.IsError)
            {
                ModelState.AddModelError("", response.Message[0].Value);
                return View(model);
            }

            return RedirectToAction("OrgLicenseList", new { orgName = "" });
        }
        #endregion  


    }
}