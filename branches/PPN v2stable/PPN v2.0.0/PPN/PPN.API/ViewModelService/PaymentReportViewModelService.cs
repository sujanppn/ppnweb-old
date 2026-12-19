using System;
using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Service.Payment;
using PPN.API.Helper;
using NReco.PdfGenerator;
using System.IO;
using Elmah;
using PPN.Service.Reports;
using PPN.Entities.StoredProcedures.Models.Reports;

namespace PPN.API.ViewModelService
{
    public interface IPaymentReportViewModelService
    {
        CommonResponseModel GetDailyEventPaymentCollectedDetail(OrgPaymentReportCommonInput model);
        CommonResponseModel GetDailyEventPaymentCashChequeDetail(OrgPaymentReportCommonInput model);
        CommonResponseModel GetPendingEventPaymentDetail(OrgPaymentReportCommonInput model);
        CommonResponseModel GetDailyEventPaymentDetail(OrgPaymentReportCommonInput model);
        CommonResponseModel GetEventPaymentReportOfUser(EventPaymentReportByUser_Input model);

        CommonResponseModel GetDailyMembershipPaymentDetail(OrgPaymentReportCommonInput model);

        CommonResponseModel GetAccountingReportByMonthSummaryPdf(int year, int month);

        CommonResponseModel GetPPNIncomeOrganizationwisePdf(int year, int month);
    }
    public class PaymentReportViewModelService : IPaymentReportViewModelService
    {

        private readonly IPaymentReportService _paymentReportService;
        private readonly CustomUserManager _userManager;

        private readonly IReportService _reportService;

        public PaymentReportViewModelService(IPaymentReportService paymentReportService, IReportService reportService)
        {
            _userManager = Startup.UserManagerFactory();
            _paymentReportService = paymentReportService;
            _reportService = reportService;
        }


        public CommonResponseModel GetDailyEventPaymentCollectedDetail(OrgPaymentReportCommonInput model)
        {
          //  var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = CommonHelper.ReqUserId();
            var data = _paymentReportService.GetDailyEventPaymentCollectedDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetDailyEventPaymentCashChequeDetail(OrgPaymentReportCommonInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = user.UserId;
            var data = _paymentReportService.GetDailyEventPaymentCashChequeDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetPendingEventPaymentDetail(OrgPaymentReportCommonInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = user.UserId;
            var data = _paymentReportService.GetPendingEventPaymentDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }


        public CommonResponseModel GetDailyEventPaymentDetail(OrgPaymentReportCommonInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new PaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = user.UserId;
            var data = _paymentReportService.GetDailyEventPaymentDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetEventPaymentReportOfUser(EventPaymentReportByUser_Input model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new EventPaymentReportOfUser_SpInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = user.UserId;
            input.UserId = model.UserId;
            var data = _paymentReportService.GetEventPaymentReportByUser(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetDailyMembershipPaymentDetail(OrgPaymentReportCommonInput model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgMembershipPaymentReportCommonInput();
            input.OrganizationId = model.OrganizationId;
            input.PageNumber = model.PageNumber;
            input.PageSize = model.PageSize;
            input.ShowAll = model.ShowAll;
            input.PaidFromDate = model.StartDate;
            input.PaidToDate = model.EndDate;
            input.RequestingUserId = user.UserId;
            var data = _paymentReportService.GetDailyMembershipPaymentDetail(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetAccountingReportByMonthSummaryPdf( int year, int month)
        {
            var returnModel = new CommonResponseModel();
            var pdfHtml = "";
            var model = new OrgMonthlyPaymentReportListModel();
            model.Year = year;
            model.Month = month;
            model.IsPrint = true;
            model.Payment=_reportService.OrgPaymentReportMonthly(year, month, CommonHelper.ReqUserId());

            pdfHtml = CommonHelper.RenderPartial("~/Areas/Admin/Views/OrgPayment/AccountingReportByMonth.cshtml", model);

            var guid = Guid.NewGuid();
            var fileName = string.Format("AccountingReport_{0}.pdf", guid);
            var filePath = "~/Content/files/ExportFiles/" + fileName;
            var filePathServer = CommonHelper.MapPath(filePath);
            try
            {
                var htmlToPdf = new HtmlToPdfConverter();
                htmlToPdf.Size = PageSize.A4;
                htmlToPdf.Orientation = PageOrientation.Landscape;
                var file = htmlToPdf.GeneratePdf(pdfHtml, null);
                using (var fileStream = new FileStream(filePathServer, FileMode.Create, FileAccess.Write))
                {
                    fileStream.Write(file, 0, file.Length);
                }
                returnModel.Data = filePath + "," + fileName;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }

        public CommonResponseModel GetPPNIncomeOrganizationwisePdf(int year, int month)
        {
            var returnModel = new CommonResponseModel();
            var pdfHtml = "";
            var model = new PPNIncomeOrganizationwiseReportListModel();
            model.Year = year;
            model.Month = month;
            model.IsPrint = true;
            model.Payment = _reportService.PPNIncomeOrganizationwiseGet(year, month, CommonHelper.ReqUserId());

            pdfHtml = CommonHelper.RenderPartial("~/Areas/Admin/Views/OrgPayment/PPNIncomeOrganizationwise.cshtml", model);

            var guid = Guid.NewGuid();
            var fileName = string.Format("PPNIncome_{0}.pdf", guid);
            var filePath = "~/Content/files/ExportFiles/" + fileName;
            var filePathServer = CommonHelper.MapPath(filePath);
            try
            {
                var htmlToPdf = new HtmlToPdfConverter();
                htmlToPdf.Size = PageSize.A4;
                htmlToPdf.Orientation = PageOrientation.Landscape;
                var file = htmlToPdf.GeneratePdf(pdfHtml, null);
                using (var fileStream = new FileStream(filePathServer, FileMode.Create, FileAccess.Write))
                {
                    fileStream.Write(file, 0, file.Length);
                }
                returnModel.Data = filePath + "," + fileName;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return returnModel;
        }
    }
}