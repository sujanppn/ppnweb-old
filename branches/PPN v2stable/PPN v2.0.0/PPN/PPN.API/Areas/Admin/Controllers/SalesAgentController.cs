using System;
using System.Linq;
using System.Net.Mime;
using System.Web.Mvc;
using PPN.API.ViewModel.SalesAgent;
using PPN.API.ViewModelService;
using PPN.Service.Common;
using PPN.Service.User;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "Admin")]
    public class SalesAgentController : Controller
    {
        private readonly ISalesAgentViewModelService _salesAgentViewModelService;
        private readonly ICommonService _commonService;
        private readonly IOrganizationInfoService _organizationInfoService;
        public SalesAgentController(ISalesAgentViewModelService salesAgentViewModelService,
            ICommonService commonService, IOrganizationInfoService organizationInfoService)
        {
            _salesAgentViewModelService = salesAgentViewModelService;
            _commonService = commonService;
            _organizationInfoService = organizationInfoService;
        }

        public ActionResult Index(string agentName)
        {
            var inputModel = new SalesAgentGetViewModel();
            inputModel.ShowAll = 1;
            inputModel.SearchText = agentName;
            ViewBag.AgentName = agentName;
            var data = _salesAgentViewModelService.GetSalesAgentList(inputModel).Data;
            return View(data);
        }

        public ActionResult DeleteSalesAgent(int id)
        {
            var data = _salesAgentViewModelService.DeleteSalesAgent(id);
            return RedirectToAction("Index");
        }

        //DeleteSalesAgent

        public ActionResult AgentOrganizations(int userid)
        {
            var data = _salesAgentViewModelService.GetSalesAgentWithPackage(userid);
            return View(data);
        }

        [HttpGet]
        public ViewResult Create()
        {
            var organizationList = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationList, "Key", "Value");
            return View();
        }
        // SalesAgentAddViewModel
        [HttpPost]
        public ActionResult Create(SalesAgentAddViewModel model)
        {
            if (ModelState.IsValid)
            {
                var response = _salesAgentViewModelService.AddSalesAgent(model);
                if (!response.IsError)
                {
                    return RedirectToAction("Index");
                }
                foreach (var item in response.Message)
                {
                    ModelState.AddModelError("", item.Value);
                }
            }
            var organizationList = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationList, "Key", "Value");

            return View(model);

        }
        [HttpGet]
        public ActionResult OrgSalesAgent(int salesAgentId,string name)
        {

            var input = new OrgSalesAgentGetViewModel();
            input.SalesAgentId = salesAgentId;
            input.ShowAll = 1;
            ViewBag.salesAgentId = salesAgentId;
            ViewBag.Name = name;
            var data = _salesAgentViewModelService.OrgSalesAgentGet(input);
            return View(data);

        }


        public ActionResult GetSalesAgentListPartial(int orgId)
        {
            var input = new OrgSalesAgentGetViewModel();
            input.ShowAll = 1;
            input.OrganizationId = orgId;
            var data = _salesAgentViewModelService.OrgSalesAgentGet(input);
            return PartialView(data);
        }


        [HttpGet]
        public ActionResult OrgSalesAgentCreate(int salesAgentId,string name)
        {
            var model = new OrgSalesAgentUpdateModelViewModel();
            model.Commissions = new System.Collections.Generic.List<CommissionTypeInputViewModel>();
            model.SalesAgentId = salesAgentId;
            model.UserFullName = name;
            var commissionType = _commonService.CommissionTypeGet();
            if (commissionType != null && commissionType.Count > 0)
            {
                ViewBag.CommissionTypeList = commissionType;
            }

            var organizationList = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationList, "Key", "Value");
            return View(model);

        }

        [HttpPost]
        public ActionResult OrgSalesAgentCreate(OrgSalesAgentUpdateModelViewModel model)
        {

            if (ModelState.IsValid)
            {
                var response = _salesAgentViewModelService.UpdateOrgSalesAgent(model);
                if (!response.IsError)
                {
                    return RedirectToAction("Index");
                }
                foreach (var item in response.Message)
                {
                    ModelState.AddModelError("", item.Value);
                }

            }
            var commissionType = _commonService.CommissionTypeGet();
            if (commissionType != null && commissionType.Count > 0)
            {
                ViewBag.CommissionTypeList = commissionType;
            }
            var organizationList = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationList, "Key", "Value");
            return View(model);

        }


        [HttpGet]
        public ActionResult OrgSalesAgentUpdate(int orgSalesAgentId)
        {
            var data = _salesAgentViewModelService.OrgSalesAgentDetail(orgSalesAgentId);
            var model = new OrgSalesAgentUpdateModelViewModel();
            model.Commissions = new System.Collections.Generic.List<CommissionTypeInputViewModel>();
            foreach (var item in data.Packages)
                model.Commissions.Add(new CommissionTypeInputViewModel {Id=item.CommissionTypeId,Checked=true,CommissionPercent=item.CommissionPercent,Value=item.CommissionPercent.ToString()});
            model.EffectiveDate = data.EffectiveDate;
            model.EffectiveToDate = data.EffectiveToDate;
            model.OrganizationId = data.OrganizationId;
            model.OrganizationName = data.OrganizationName;
            model.SalesAgentId = data.SalesAgentId;
            model.OrgSalesAgentId = data.OrgSalesAgentId;
            model.UserFullName = data.UserFullName;
            model.UserId = data.UserId;
            model.OrganizationId = data.OrganizationId;
           
            if (data==null)
            {
                return RedirectToAction("Index");
            }
            var commissionType = _commonService.CommissionTypeGet();
            if (commissionType != null && commissionType.Count > 0)
            {
                ViewBag.CommissionTypeList = commissionType;
            }
            return View(model);

        }

        [HttpPost]
        public ActionResult OrgSalesAgentUpdate(OrgSalesAgentUpdateModelViewModel model)
        {

            if(ModelState.IsValid)
            {
                var response = _salesAgentViewModelService.UpdateOrgSalesAgent(model);
                if (!response.IsError)
                {
                    return RedirectToAction("Index");
                }
                foreach (var item in response.Message)
                {
                    ModelState.AddModelError("", item.Value);
                }

                return RedirectToAction("Index");
            }
            var commissionType = _commonService.CommissionTypeGet();
            if (commissionType != null && commissionType.Count > 0)
            {
                ViewBag.CommissionTypeList = commissionType;
            }
            return View(model);

        }



        //[HttpPost]
        //public ActionResult Create(SalesAgentUpdateModelViewModel model)
        //{
        //    if (ModelState.IsValid)
        //    {
        //        var response=_salesAgentViewModelService.UpdateSalesAgent(model);
        //        if (!response.IsError)
        //        {
        //            return RedirectToAction("Index");
        //        }
        //        foreach (var item in response.Message)
        //        {
        //            ModelState.AddModelError("",item.Value);
        //        }
        //    }

        //    var data = _commonService.CommissionTypeGet();
        //    if (data != null && data.Count > 0)
        //    {
        //        ViewBag.CommissionTypeList = data;
        //    }
        //    var organizationList = _organizationInfoService.GetAllOrganizationDdl();
        //    ViewBag.OrganizationId = new SelectList(organizationList, "Key", "Value");

        //    return View(model);

        //}

        [HttpGet]
        public ViewResult PaymentHistory(int salesAgentId, int orgId, string agentName, int? year, string orgName)
        {
            ViewBag.Year = new SelectList(Enumerable.Range(2017, (DateTime.Now.Year - 2017) + 2).Reverse(), year ?? DateTime.Today.Year);
            ViewBag.AgentName = agentName;
            ViewBag.OrgName = orgName;
            var model = new SalesAgentPaymentHistoryViewModel()
            {
                OrganizationId = orgId,
                SalesAgentId = salesAgentId,
                PageSize = 1,
                PageNumber = 1,
                ShowAll = true,
                Year = year ?? DateTime.Today.Year
            };
            var history = _salesAgentViewModelService.GetPaymentHistory(model);
            return View(history.Data);
        }

        [HttpGet]
        public ViewResult Pay(int agentId, int orgId)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationName = organizationInfos.FirstOrDefault(t => t.Key == orgId).Value;

            var model = new SalesAgentPaymentViewModel()
            {
                OrganizationId = orgId,
                SalesAgentId = agentId
            };
            return View(model);
        }

        [HttpPost]
        public ActionResult Pay(SalesAgentPaymentViewModel model)
        {
            if (ModelState.IsValid)
            {
                var response = _salesAgentViewModelService.PayToAgent(model);
                if (response.IsError)
                {
                    if (response.Message.Any())
                    {
                        foreach (var item in response.Message)
                        {
                            ModelState.AddModelError("", item.Value);
                        }
                    }
                    return RedirectToAction("Pay", new { orgId = model.OrganizationId });
                }
            }
            else
            {
                ModelState.AddModelError("", "Unable to settle reservation payment.");
                return RedirectToAction("Pay", new { orgId = model.OrganizationId });
            }
            var year = Convert.ToDateTime(model.PaidDate);
            return RedirectToAction("Index", new { orgId = model.OrganizationId, AgentName = "" });
        }

        public ViewResult GetAgentCommissionTransactionSummaryDetail(int userId, DateTime? startDate, DateTime? endDate, string agentName = "")
        {
            ViewBag.AgentName = agentName;
            if (startDate == null)
            {
                var startDateTemp =  DateTime.Now.AddMonths(-1);
                startDate = new DateTime(startDateTemp.Year, startDateTemp.Month, startDateTemp.Day);
            }
              
            if (endDate == null)
            {
                var endDateTemp = DateTime.Now;
                endDate = new DateTime(endDateTemp.Year, endDateTemp.Month, endDateTemp.Day);
            }
            ViewBag.StartDate = startDate.Value.ToShortDateString();
            ViewBag.EndDate = endDate.Value.ToShortDateString();
            if (startDate.Value > endDate.Value)
            {
                ModelState.AddModelError("", "Start date can not be greater than End date.");
                return View("AgentCommission");
            }
            var response = _salesAgentViewModelService.GetSalesAgentTransactionSummary(userId, startDate, endDate);
            return View("AgentCommission", response.Data);
        }


        public FileResult GetAgentCommissionTransactionSummaryDownload(int userId, DateTime? startDate, DateTime? endDate, string agentName = "")
        {

            ViewBag.AgentName = agentName;
            ViewBag.StartDate = startDate != null ? startDate.Value.ToShortDateString() : "";
            ViewBag.EndDate = endDate != null ? endDate.Value.ToShortDateString() : "";

            var data = _salesAgentViewModelService.GetSalesAgentTransactionSummaryPdf(userId, startDate, endDate, agentName);
            var fileAndNameStr = data.Data.ToString().Split(',').ToList();//file path and file name list
            var path = System.Web.HttpContext.Current.Server.MapPath(fileAndNameStr[0]); //file path
            byte[] fileBytes = System.IO.File.ReadAllBytes(path);
            return File(fileBytes, MediaTypeNames.Application.Octet, fileAndNameStr[1]); //file name
        }

    }
}