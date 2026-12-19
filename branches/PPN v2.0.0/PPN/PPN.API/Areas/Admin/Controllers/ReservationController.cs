using PPN.API.Areas.Admin.Models;
using PPN.API.Models.Kendoui;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Service.Reservation;
using PPN.Service.User;
using System;
using System.Linq;
using System.Web.Mvc;

namespace PPN.API.Areas.Admin.Controllers
{
    [System.Web.Http.Authorize(Users = "Admin")]
    public class ReservationController : Controller
    {
        private readonly IReservationService _reservationService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IReservationViewModelService _reservationViewModelService;

        public ReservationController(IReservationService reservationService
            , IOrganizationInfoService organizationInfoService
            , IReservationViewModelService reservationViewModelService)
        {
            _reservationService = reservationService;
            _organizationInfoService = organizationInfoService;
            _reservationViewModelService = reservationViewModelService;
        }

        public ActionResult Index()
        {
            return RedirectToAction("ReservationTypeList");
        }

        public ViewResult ReservationTypeList()
        {
            var data = _reservationService.GetReservationTypeSelectList(0);
            return View(data);
        }

        public ActionResult ReservationTypeUpdate(int id = 0)
        {
            if (id == 0)
                return View(new ReservationTypeSelectListModel());
            var data = _reservationService.GetReservationTypeSelectList(id).FirstOrDefault();
            return View(data ?? new ReservationTypeSelectListModel());
        }

        //
        // POST: /Admin/Reservation/Create
        [HttpPost]
        public ActionResult ReservationTypeUpdate(ReservationTypeSelectListModel model)
        {
            try
            {
                var inputModel = new ReservationTypeSaveInputModel { ActionType = "CREATE" };
                if (model.ReservationTypeId > 0)
                    inputModel.ActionType = "UPDATE";
                inputModel.ReservationTypeId = model.ReservationTypeId;
                inputModel.IsActive = model.IsActive;
                inputModel.LookupName = model.LookupName;
                inputModel.ReservationTypeName = model.ReservationTypeName;
                _reservationService.ReservationTypeUpdate(ref inputModel);
                if (inputModel.MsgType == "OK")
                    return RedirectToAction("ReservationTypeList");
                ModelState.AddModelError("", inputModel.MsgText);
                return View(model);
            }
            catch
            {
                return View();
            }
        }


        //[HttpGet]
        //public ActionResult Delete(int id) {
        //    var data = _reservationService.GetReservationTypeSelectList(id).FirstOrDefault();
        //    return View();
        //}
        //
        // POST: /Admin/Reservation/Delete/5
        //[HttpPost]
        public ActionResult Delete(int id)
        {
            try
            {
                var data = _reservationService.GetReservationTypeSelectList(id).FirstOrDefault();
                if (data != null)
                {
                    var inputModel = new ReservationTypeSaveInputModel();
                    inputModel.ActionType = "DELETE";
                    inputModel.ReservationTypeId = data.ReservationTypeId;
                    _reservationService.ReservationTypeUpdate(ref inputModel);
                }
                return RedirectToAction("ReservationTypeList");
            }
            catch
            {
                return View();
            }
        }

        public ActionResult AddReservationPayment(int orgId)
        {
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.Organizations = new SelectList(organizationInfos, "Key", "Value", orgId);
            var data = new SettlementViewModel();
            var now = DateTime.Now;
            data.PaidDate = now;
            data.OrganizationId = orgId;
            return View(data);
        }

        [HttpPost]
        public ActionResult ReservationPaymentList(DataSourceRequest request, OrgPaymentReportCommonInput model)
        {
            var input = new ReservationPaymentReport_InputModel();
            input.OrganizationId = model.OrganizationId;
            //input.PageNumber = model.page ?? 1;
            //input.PageSize = model.PageSize ?? 50;
            //input.ShowAll = model.ShowAll;
            if (model.StartDate == null)
                model.StartDate = DateTime.UtcNow.AddYears(-1);

            input.StartDate = model.StartDate != null ? model.StartDate.Value : new DateTime(2017, 01, 01);
            input.EndDate = model.EndDate.Value;
            input.PaidByName = model.SearchText;
            input.Title = model.SearchText2;
            input.IsSystemRequest = true;
            input.IsSettled = false;
            var data = _reservationService.GetReservationPaymentReport(input);
            //if (data.Pagination == null)
            //    data.Pagination = new Pagination { TotalRecords = data.DailyEventPayment.Count };
            var gridModel = new DataSourceResult
            {
                Data = data,
                Total = 2 //data.Pagination.TotalRecords
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        [HttpPost]
        public ActionResult SettleReservationPayment(SettlementViewModel model)
        {
            CommonResponseModel _response = new CommonResponseModel();
            if (ModelState.IsValid)
            {
                _response = _reservationViewModelService.PaymentSettlementUpdate(model, "Reservation");
                if (_response.IsError)
                {
                    if (_response.Message.Any())
                    {
                        foreach (var item in _response.Message)
                        {
                            ModelState.AddModelError("", item.Value);
                        }
                    }
                    return RedirectToAction("AddReservationPayment", new { orgId = model.OrganizationId});
                }
            }
            else
            {
                ModelState.AddModelError("", "Unable to settle reservation payment.");
                return RedirectToAction("AddReservationPayment", new { orgId = model.OrganizationId });
            }
            var year = Convert.ToDateTime(model.PaidDate);
            return RedirectToAction("List","OrgPayment", new { orgId = model.OrganizationId, year = year.Year });
        }
    }
}
