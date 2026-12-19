using PPN.Service.Organization;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Web.Mvc;
using Elmah;
using PPN.Entities.StoredProcedures.Models;


namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class OrganizationUsesController : Controller
    {
        private readonly IOrganizationUsesServices _organizationUsesServices;
        private readonly IOrganizationInfoService _organizationInfoService;

        public OrganizationUsesController(IOrganizationUsesServices organizationUsesServices, IOrganizationInfoService organizationInfoService)
        {
            _organizationUsesServices = organizationUsesServices;
            _organizationInfoService = organizationInfoService;
        }

        public ActionResult Index(int organizationId = 0,string organizationName="",string LicenseType="", DateTime? fromDate = null, DateTime? toDate = null)
        {
            //var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.LicenseType = LicenseType;
            ViewBag.LicenseType = organizationName??"";
            //if (organizationId == 0)
            //    ViewBag.OrgId = 0;// organizationInfos.First().Key;
            //else
            //    ViewBag.OrgId = organizationId;
            if (fromDate == null && toDate == null)
            {
                DateTime d = DateTime.Now.Date;
                toDate = d;
                fromDate = d.AddMonths(-1);
            }
            ViewBag.FromDate = Convert.ToDateTime(fromDate).ToString("MM/dd/yyyy");
            ViewBag.ToDate = Convert.ToDateTime(toDate).ToString("MM/dd/yyyy");

            try
            {
                var inputmodel = new OrganizationUsesGetInputModel();
                inputmodel.OrganizationId = organizationId;
                inputmodel.FromDate = fromDate;
                inputmodel.ToDate = toDate;
                inputmodel.LicenseType = LicenseType;
                inputmodel.OrganizationName = organizationName;
                var data = _organizationUsesServices.GetOrganizationUsesList(inputmodel) ??new List<OrganizationUsesListModel>();
                return View(data);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return View(new List<OrganizationUsesListModel>());
        }

    }
}