using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Web;
using System.Web.Mvc;
using Microsoft.AspNet.Identity;
using PPN.API.Areas.Admin.Models;
using PPN.API.Models.Kendoui;
using PPN.API.Models.Messages;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.Organization;
using PPN.Service.Payment;
using PPN.Service.Reports;
using PPN.Service.User;
using PPN.Entities.StoredProcedures.Models.Reports;
using PPN.API.Helper;
using System.Globalization;
using System.Net.Mime;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class OrgPaymentController : Controller
    {
        // GET: Admin/OrgPayment
        private readonly IReportService _reportService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrganizationService _organizationService;
        private readonly CustomUserManager _userManager;
        private readonly IPaymentReportService _paymentReportService;

        private readonly IPaymentReportViewModelService _paymentReportViewModelService;


        public OrgPaymentController(IReportService reportService, IOrganizationInfoService organizationInfoService, IOrganizationService organizationService, IPaymentReportService paymentReportService
            ,IPaymentReportViewModelService paymentReportViewModelService)
        {
            _reportService = reportService;
            _organizationInfoService = organizationInfoService;
            _organizationService = organizationService;
            _paymentReportService = paymentReportService;
            _paymentReportViewModelService = paymentReportViewModelService;
            _userManager = Startup.UserManagerFactory();
        }
        public ActionResult Index()
        {
            return RedirectToAction("List");
            return View();
        }

        [HttpPost]
        public ActionResult EventPaymentList(DataSourceRequest request, OrgPaymentReportCommonInput model)
        {
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.page ?? 1;
            input.PageSize = model.PageSize ?? 50;
            input.ShowAll = model.ShowAll;
            if (model.StartDate == null)
                model.StartDate = DateTime.UtcNow.AddYears(-1);
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.SearchByEventTitle = model.SearchText2;
            input.SearchByPlayerName = model.SearchText;
            input.IsSystemUser = true;
            input.SettledPaymentOnly = false;
            var data = _paymentReportService.GetDailyEventPaymentDetail(input);
            if (data.Pagination == null)
                data.Pagination = new Pagination { TotalRecords = data.DailyEventPayment.Count };
            var gridModel = new DataSourceResult
            {
                Data = data.DailyEventPayment,
                Total = data.Pagination.TotalRecords
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }
        [HttpPost]
        public ActionResult MembershipPaymentList(DataSourceRequest request, OrgPaymentReportCommonInput model)
        {
            var input = new OrgMembershipPaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.page ?? 1;
            input.PageSize = model.PageSize ?? 50;
            input.ShowAll = model.ShowAll;
            if (model.StartDate == null)
                model.StartDate = DateTime.UtcNow.AddYears(-1);
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.SearchByMembershipCategory = model.SearchText2;
            input.SearchByPlayerName = model.SearchText;
            input.IsSystemUser = true;
            input.SettledPaymentOnly = false;
            var data = _paymentReportService.GetDailyMembershipPaymentDetail(input);
            if (data.Pagination == null)
                data.Pagination = new Pagination { TotalRecords = data.DailyMembershipPayment.Count };
            var gridModel = new DataSourceResult
            {
                Data = data.DailyMembershipPayment,
                Total = data.Pagination.TotalRecords
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        public ActionResult GetEventPaymentByOrg(OrgPaymentReportCommonInput model)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.IsSystemUser = true;
            input.SettledPaymentOnly = false;
            var data = _paymentReportService.GetDailyEventPaymentDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return null;
        }

        public ActionResult List(int? orgId, int? year)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrgId = new SelectList(organizationInfos, "Key", "Value", orgId);
            ViewBag.Year = new SelectList(Enumerable.Range(2016, (DateTime.Now.Year - 2016) + 1).Reverse());
            if (orgId.HasValue && year.HasValue)
            {
                var startdate = new DateTime(Convert.ToInt32(year), 1, 1);
                var endDate = startdate.AddYears(1).AddDays(-1);
                var data = _reportService.OrgPaymentReport(1, Convert.ToInt32(orgId), startdate, endDate);
                return View(data);

            }
            return View();
        }

        #region OrgPayment Monthly Report - By Amrit
        public ActionResult AccountingReportByMonth(int? year, int? month)
        {

            ViewBag.IsDownload = "false";

            if (year == null)
                year = DateTime.Now.Year;
            //if (month == null)
            //    month = 1;

            ViewBag.SelectedYear = year;

            ViewBag.Year = new SelectList(Enumerable.Range(2016, (DateTime.Now.Year - 2016) + 1).Reverse(), year);

            ViewBag.Month= DateTimeFormatInfo
                       .InvariantInfo
                       .MonthNames
                       .Select((monthName, index) => new SelectListItem
                       {
                           Value = (index + 1).ToString(),
                           Text = monthName,
                           Selected = ((index + 1) == month)
                       });
           
            var userId = CommonHelper.ReqUserId();
            var model = new OrgMonthlyPaymentReportListModel();
            model.Year = year??0;
            model.Month = month??0;
            model.Payment = _reportService.OrgPaymentReportMonthly(year ?? DateTime.Now.Year, month ?? 0, userId);
            return View(model);

        }

        public ActionResult PPNIncomeOrganizationwise(int? year, int? month)
        {
            ViewBag.IsDownload = "false";
            if (year == null)
                year = DateTime.Now.Year;
            ViewBag.SelectedYear = year;
            ViewBag.Year = new SelectList(Enumerable.Range(2016, (DateTime.Now.Year - 2016) + 1).Reverse(), year);
            ViewBag.Month = DateTimeFormatInfo
                       .InvariantInfo
                       .MonthNames
                       .Select((monthName, index) => new SelectListItem
                       {
                           Value = (index + 1).ToString(),
                           Text = monthName,
                           Selected = ((index + 1) == month)
                       });
            var userId = CommonHelper.ReqUserId();
            var model = new PPNIncomeOrganizationwiseReportListModel();
            model.Year = year ?? 0;
            model.Month = month ?? 0;
            model.Payment = _reportService.PPNIncomeOrganizationwiseGet(year ?? DateTime.Now.Year, month ?? 0, userId);
            return View(model);
        }

        public ActionResult PPNIncomeOrganizationwiseDetail(int ordId, int? year, int? month)
        {
             var userId = CommonHelper.ReqUserId();
             var data= _reportService.PPNIncomeOrganizationwiseGetDetail(ordId, year ?? DateTime.Now.Year, month ?? 0, userId);
            return View(data);
        }


        public FileResult PPNIncomeOrganizationwiseDownload(int year, int month)
        {
            ViewBag.Year = year;
            ViewBag.Month = month;
            var data = _paymentReportViewModelService.GetPPNIncomeOrganizationwisePdf(year, month);
            var fileAndNameStr = data.Data.ToString().Split(',').ToList();//file path and file name list
            var path = System.Web.HttpContext.Current.Server.MapPath(fileAndNameStr[0]); //file path
            byte[] fileBytes = System.IO.File.ReadAllBytes(path);
            return File(fileBytes, MediaTypeNames.Application.Octet, fileAndNameStr[1]); //file name
        }


        public FileResult GetAccountingReortByMonthSummaryDownload(int year, int month)
        {
          
            ViewBag.Year = year;
            ViewBag.Month = month;
            var data = _paymentReportViewModelService.GetAccountingReportByMonthSummaryPdf(year, month);
            var fileAndNameStr = data.Data.ToString().Split(',').ToList();//file path and file name list
            var path = System.Web.HttpContext.Current.Server.MapPath(fileAndNameStr[0]); //file path
            byte[] fileBytes = System.IO.File.ReadAllBytes(path);
            return File(fileBytes, MediaTypeNames.Application.Octet, fileAndNameStr[1]); //file name
        }

        #endregion


        #region PPNtoOrgPayment

        public ActionResult OrgPaymentList(int orgId, int year, int month)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgId);
            ViewBag.OrgTitle = organizationInfos.FirstOrDefault(x => x.Key == orgId).Value;

            var startdate = new DateTime(year, month, 1);
            var endDate = startdate.AddMonths(1).AddDays(-1);
            var input = new OrgPaymentAmount_GetInput
            {
                OrganizationId = orgId,
                StartDate = startdate,
                EndDate = endDate,
                ShowAll = true
            };
            var data = _organizationService.GetPPNtoOrgPaymentList(input);
            return View(data);
        }

        //Rep.OrgPaymentDtl
        public ActionResult OrgPaymentDetails(int orgPaymentId, string orgName)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            // ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgPaymentId);
            ViewBag.OrgTitle = orgName;// organizationInfos.FirstOrDefault(x => x.Key == orgPaymentId).Value;

            var input = new OrgPaymentDetailList_GetInput
            {
                OrgPaymentId = orgPaymentId,
                RootURL = "",
                ShowAll = true
            };

            var data = _organizationService.GetOrgPaymentsList(input);
            return View(data);
        }


        public ActionResult AddOrgMembershipPayment(int? orgId)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgId);
            var data = new PPNtoOrgPaymentViewModel();
            var now = DateTime.Now;
            data.PaidDate = now;
            return View(data);
        }

        [HttpPost]
        public ActionResult AddOrgMembershipPayment(PPNtoOrgPaymentViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", model.OrganizationId);
            var input = new OrgPaymentUpdateInput();
            if (ModelState.IsValid)
            {
                var fileName = "";
                if (model.File != null)
                {
                    fileName = Path.GetFileName(model.File.FileName);
                }
                var guid = Guid.NewGuid().ToString();
                input.ActionType = "ADD";
                input.OrganizationId = model.OrganizationId;
                input.Amount = model.Amount;
                if (model.File != null)
                {
                    input.ReferenceFile = string.IsNullOrEmpty(model.File.FileName) ? "" : "/OrgPayment/" + guid + fileName;
                }

                input.ReferenceFileCode = guid;
                input.CreatedDate = DateTime.UtcNow;
                input.CreatedBy = user.UserId;
                input.PaymentType = model.PaymentType;
                input.TransactionNo = model.TransactionNo;
                input.BankBranchAddress = model.BankBranchAddress;
                input.BankName = model.BankName;
                input.AccountName = model.AccountName;
                input.AccountNumber = model.AccountNumber;
                input.OrgMembershipPaymentIds = model.OrgMembershipPaymentIds;
                try
                {
                    input.PaidDate = model.PaidDate;
                }
                catch (Exception ex)
                {
                    input.PaidDate = DateTime.UtcNow;

                }

                var data = string.IsNullOrEmpty(fileName) || Upload(model.File, guid);
                if (data)
                {
                    _organizationService.UpdatePPNtoOrgPayment(input);
                }
                else
                {
                    input.MsgText = "Error while Uploading file";
                }
            }
            if (input.MsgType == "OK")
            {
                ViewBag.Message = "successful";
                var year = Convert.ToDateTime(model.PaidDate);
                return RedirectToAction("List", new { orgId = model.OrganizationId, year = year.Year });

            }
            ViewBag.Message = input.MsgText;
            return View(model);
        }


        public ActionResult AddOrgPayment(int? orgId)
        {
            var userId = CommonHelper.ReqUserId();
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();

            // Getting list of admin coaches to show in dropdown during settlement
            //if(orgId > 0)
            //{
            //    var getadmincoacheswithcc = _organizationInfoService.GetAdminCoachWhoHaveCC(userId, orgId.Value);
            //    ViewBag.AdminCoachWithCC = getadmincoacheswithcc;
            //}



            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgId);
            var data = new PPNtoOrgPaymentViewModel();
            var now = DateTime.Now;
            data.PaidDate = now;
            return View(data);
        }

        [HttpPost]
        public ActionResult AddOrgPayment(PPNtoOrgPaymentViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", model.OrganizationId);
            var input = new OrgPaymentUpdateInput();
            if (ModelState.IsValid)
            {
                var fileName = "";
                if (model.File != null)
                {
                    fileName = Path.GetFileName(model.File.FileName);
                }
                var guid = Guid.NewGuid().ToString();
                input.ActionType = "ADD";
                input.OrganizationId = model.OrganizationId;
                input.Amount = model.Amount;
                if (model.File != null)
                {
                    input.ReferenceFile = string.IsNullOrEmpty(model.File.FileName) ? "" : "/OrgPayment/" + guid + fileName;
                }

                input.ReferenceFileCode = guid;
                input.CreatedDate = DateTime.UtcNow;
                input.CreatedBy = user.UserId;
                input.PaymentType = model.PaymentType;
                input.TransactionNo = model.TransactionNo;
                input.BankBranchAddress = model.BankBranchAddress;
                input.BankName = model.BankName;
                input.AccountName = model.AccountName;
                input.AccountNumber = model.AccountNumber;
                input.EventPaymentIds = model.EventPaymentIds;
                try
                {
                    input.PaidDate = model.PaidDate;
                }
                catch (Exception ex)
                {
                    input.PaidDate = DateTime.UtcNow;

                }

                var data = string.IsNullOrEmpty(fileName) || Upload(model.File, guid);
                if (data)
                {
                    _organizationService.UpdatePPNtoOrgPayment(input);
                }
                else
                {
                    input.MsgText = "Error while Uploading file";
                }
            }
            if (input.MsgType == "OK")
            {
                ViewBag.Message = "successful";
                var year = Convert.ToDateTime(model.PaidDate);
                return RedirectToAction("List", new { orgId = model.OrganizationId, year = year.Year });

            }
            ViewBag.Message = input.MsgText;
            return View(model);
        }

        public ActionResult DeleteOrgPayment(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationService.GetOrgPaymentById(id, user.UserId);
            if (data != null)
            {
                var model = new OrgPaymentUpdateInput();
                model.OrgPaymentId = id;
                model.ActionType = "DELETE";
                _organizationService.UpdatePPNtoOrgPayment(model);

                if (!string.IsNullOrEmpty(data.ReferenceFile))
                {
                    try
                    {
                        DeleteOldFile(data.ReferenceFile);
                    }
                    catch (Exception)
                    {
                    }

                }
                var year = Convert.ToDateTime(data.PaidDate);
                return RedirectToAction("OrgPaymentList", new { orgId = data.OrganizationId, year = year.Year, month = year.Month });
            }



            return RedirectToAction("List");
        }

        public bool Upload(HttpPostedFileBase file, string guid)
        {
            try
            {
                if (file.ContentLength > 0)
                {
                    var fileName = Path.GetFileName(file.FileName);
                    var subPath = Path.Combine(Server.MapPath("~/OrgPayment/"));
                    if (!Directory.Exists(subPath))
                    {
                        Directory.CreateDirectory(subPath);
                    }
                    var path = Path.Combine(Server.MapPath("~/OrgPayment/"), guid + fileName);
                    file.SaveAs(path);
                }

                return true;
            }
            catch (Exception ex)
            {

                return false;
            }

        }

        //public ActionResult EditPPNtoOrgPayment(int id)
        //{
        //    //In progress
        //    PPNTransctionFeeModel data = _organizationService.GetPPNTransactionFee(null, id).FirstOrDefault(x => x.PPNTransactionFeeId == id);
        //    if (data == null)
        //        return RedirectToAction("PPNtoOrgPaymentList");


        //    var output = new PPNTransactionFeeViewModel
        //    {
        //        PPNTransactionFeeId = data.PPNTransactionFeeId,
        //        UpToCost = data.UptoCost,
        //        TransactionFee = data.TransactionFee,
        //        OrgCommissionPercent = data.OrgCommissionPercent
        //    };
        //    return View(output);
        //}

        //[HttpPost]
        //public ActionResult EditPPNtoOrgPayment(PPNtoOrgPaymentViewModel model)
        //{
        //    var input = new OrgPaymentUpdateInput();
        //    if (ModelState.IsValid)
        //    {
        //        var fileName = Path.GetFileName(model.File.FileName);
        //        //var path = Path.Combine(Server.MapPath("~/OrgPayment/" + guid), fileName);
        //        input.ActionType = "UPDATE";
        //        input.Amount = model.Amount;
        //        input.ReferenceFile = string.IsNullOrEmpty(model.File.FileName) ? model.FileName : "/OrgPayment/" + model.FileCode + "/" + fileName;
        //        bool oldFileDelete = string.IsNullOrEmpty(fileName) || DeleteOldFile(model.FileName);
        //        bool data = string.IsNullOrEmpty(fileName) || Upload(model.File, model.FileCode);

        //        if (data)
        //        {
        //            _organizationService.SavePPNtoOrgPayment(input);
        //        }
        //        else
        //        {
        //            input.MsgText = "Error while Uploading file";
        //        }
        //    }
        //    if (input.MsgType == "OK")
        //    {
        //        //return RedirectToAction("PPNTransactionFeeList", new { orgId = model.OrgId });
        //        return View(model);
        //    }
        //    ViewBag.Message = input.MsgText;
        //    return View(model);
        //}

        public bool DeleteOldFile(string filePath)
        {
            try
            {
                string deletePath = Request.MapPath(filePath);
                if (System.IO.File.Exists(deletePath))
                {
                    System.IO.File.Delete(deletePath);
                    return true;
                }
                return false;
            }
            catch
            {
                return false;
            }
        }

        #endregion
    }
}