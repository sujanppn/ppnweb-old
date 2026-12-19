using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Web;
using AutoMapper.Internal;
using Elmah;
using NReco.PdfGenerator;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.SalesAgent;
using PPN.Entities.StoredProcedures.Models.SalesAgent;
using PPN.Service.Payment;
using PPN.Service.SalesAgent;
using System.Collections.Generic;
using Newtonsoft.Json;

namespace PPN.API.ViewModelService
{
    public interface ISalesAgentViewModelService
    {
        CommonResponseModel GetSalesAgentList(SalesAgentGetViewModel model);
        List<SalesAgentDetailModel> GetSalesAgentWithPackage(int userId, int salesAgentId = 0);
        //SalesAgentUpdateModelViewModel GetSalesAgentDetail(int userId, int salesAgentId = 0);
        CommonResponseModel GetPaymentHistory(SalesAgentPaymentHistoryViewModel model);
        CommonResponseModel PayToAgent(SalesAgentPaymentViewModel model);
        CommonResponseModel GetSalesAgentTransactionSummary(int userId, DateTime? startDate, DateTime? endDate);
        CommonResponseModel GetSalesAgentTransactionSummaryPdf(int userId, DateTime? startDate, DateTime? endDate, string agentName);
        CommonResponseModel AddSalesAgent(SalesAgentAddViewModel model);
      //  
        CommonResponseModel DeleteSalesAgent(int UserId);
        OrgSalesAgentPagination OrgSalesAgentGet(OrgSalesAgentGetViewModel model);

        CommonResponseModel UpdateOrgSalesAgent(OrgSalesAgentUpdateModelViewModel model);

        OrgSalesAgentDetailModel OrgSalesAgentDetail(int orgSalesAgentId);


    }
    public class SalesAgentViewModelService : ISalesAgentViewModelService
    {
        private readonly ISalesAgentService _salesAgentService;
        private readonly CustomUserManager _userManager;

        public SalesAgentViewModelService(ISalesAgentService salesAgentService)
        {
            _salesAgentService = salesAgentService;
            _userManager = Startup.UserManagerFactory();
        }

        public OrgSalesAgentUpdateModelViewModel GetSalesAgentDetail(int userId, int salesAgentId = 0)
        {

            var data = _salesAgentService.GetSalesAgentWithPackage(userId, salesAgentId).FirstOrDefault();
            if (data == null)
                return null;


            List<CommissionTypeInputViewModel> data2 = null;
            if (data.SalesAgentCommissionDtl!=null && !string.IsNullOrEmpty(data.SalesAgentCommissionDtl.ToString()))
            {
                try
                {
                    data2 =JsonConvert.DeserializeObject<List<CommissionTypeInputViewModel>>(data.SalesAgentCommissionDtl.ToString());
                }
                catch (Exception ex)
                {

                    ErrorSignal.FromCurrentContext().Raise(ex);
                }
            }
            if(data2==null)
                data2=new List<CommissionTypeInputViewModel>();
            var model = new OrgSalesAgentUpdateModelViewModel
            {
                EffectiveDate = data.EffectiveFrom,
                EffectiveToDate = data.EffectiveTo,
                //UserId = data.UserId,
                SalesAgentId = data.SalesAgentId,
                OrganizationId = data.OrganizationId,
                OrganizationName = data.OrganizationName,
                UserFullName = data.AgentName,
                Commissions = data2
            };


            return model;
        }

        public CommonResponseModel GetPaymentHistory(SalesAgentPaymentHistoryViewModel model)
        {
            var returnModel = new CommonResponseModel();
            var inputModel = new SalesAgentPaymentHistoryModel
            {
                SalesAgentId = model.SalesAgentId,
                OrganizationId = model.OrganizationId,
                Year = model.Year,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 25,
                ShowAll = model.ShowAll ?? true
            };
            var response = _salesAgentService.GetPaymentHistory(inputModel);
            returnModel.Data = response;
            returnModel.IsError = false;
            return returnModel;
        }

        public CommonResponseModel GetSalesAgentList(SalesAgentGetViewModel model)
        {
            var returnModel = new CommonResponseModel();
            var input = new SalesAgentGetInputModel();
            input.SearchText = model.SearchText;
            input.PageNumber = model.PageNumber ?? 1;
            input.PageSize = model.PageSize ?? 50;
            input.ShowAll = model.ShowAll ?? 0;
            var response = _salesAgentService.GetSalesAgentList(input);
            returnModel.Data = response;
            returnModel.IsError = false;
            return returnModel;
        }
        public List<SalesAgentDetailModel> GetSalesAgentWithPackage(int userId, int salesAgentId = 0)
        {
            //var returnModel = new CommonResponseModel();
            return _salesAgentService.GetSalesAgentWithPackage(userId,salesAgentId);
            //returnModel.Data = response;
            //returnModel.IsError = false;
            //return returnModel;
        }

        public CommonResponseModel PayToAgent(SalesAgentPaymentViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var outputModel = new CommonResponseModel();
            var inputModel = new SalesAgentPaymentModel
            {
                ActionType = model.PaymentId > 0 ? "UPDATE" : "ADD",
                OrgSalesAgentPaymentId = model.PaymentId,
                OrgSalesAgentId = model.SalesAgentId,
                OrganizationId = model.OrganizationId,
                Amount = model.Amount
            };
            var guid = Guid.NewGuid().ToString();
            var fileName = string.Empty;
            if (model.File != null)
            {
                fileName = Path.GetFileName(model.File.FileName);
                inputModel.ReferenceFile = string.IsNullOrEmpty(model.File.FileName) ? "" : "/SalesAgent/" + guid + fileName;
            }
            inputModel.ReferenceFileCode = guid;

            inputModel.CreatedDate = DateTime.UtcNow;
            inputModel.CreatedBy = user.UserId;

            inputModel.PaidBy = user.UserId;
            inputModel.PaidDate = DateTime.UtcNow;

            inputModel.PaymentType = model.PaymentType;
            inputModel.PaymentStatusId = (int)PaymentStatus.Paid;
            inputModel.TransactionNo = model.TransactionNo;

            inputModel.BankName = model.BankName;
            inputModel.AccountName = model.AccountName;
            inputModel.BankBranchAddress = model.BankBranchAddress;
            inputModel.AccountNumber = model.AccountNumber;

            var data = string.IsNullOrEmpty(fileName) || Upload(model.File, guid);
            if (data)
            {
                _salesAgentService.PayToAgent(ref inputModel);
            }
            else
            {
                inputModel.MsgType = "ERROR";
                inputModel.MsgText = "Error while Uploading file";
            }
            if (inputModel.MsgType == "ERROR")
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            }
            else
            {
                outputModel.IsError = false;
                outputModel.Message.Add(new KeyValue()
                {
                    Key = "",
                    Value = inputModel.MsgText
                });
            }
            return outputModel;
        }

        private bool Upload(HttpPostedFileBase file, string guid)
        {
            try
            {
                if (file.ContentLength > 0)
                {
                    var fileName = Path.GetFileName(file.FileName);
                    var subPath = Path.Combine(HttpContext.Current.Server.MapPath("~/SalesAgent/"));
                    if (!Directory.Exists(subPath))
                    {
                        Directory.CreateDirectory(subPath);
                    }
                    var path = Path.Combine(HttpContext.Current.Server.MapPath("~/SalesAgent/"), guid + fileName);
                    file.SaveAs(path);
                }
                return true;
            }
            catch (Exception ex)
            {
                return false;
            }

        }
        public CommonResponseModel GetSalesAgentTransactionSummary(int userId, DateTime? startDate, DateTime? endDate)
        {
            var returnModel = new CommonResponseModel();
            var response = _salesAgentService.GetSalesAgentTransactionSummary(userId, startDate, endDate);
            returnModel.Data = response;
            returnModel.IsError = false;
            return returnModel;
        }
        
        public CommonResponseModel UpdateOrgSalesAgent(OrgSalesAgentUpdateModelViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            var inputModel = new OrgSalesAgentUpdateModel {SalesAgentId = model.SalesAgentId};
            inputModel.ActionType = "ADD";
            if (model.OrgSalesAgentId.HasValue && model.OrgSalesAgentId>0)
            {
                inputModel.ActionType = "Update";
            }

            var sb = new StringBuilder();
            if (model.Commissions != null && model.Commissions.Any(x => x.Checked==true))
            {
                sb.Append("<CommissionArray>");
                foreach (var item in model.Commissions.Where(x => x.Checked==true))
                {
                    sb.Append("<Commission>" +
                                    "<CommissionTypeId>" + item.Id + "</CommissionTypeId>" +
                                    "<CommissionPercent>" +item.CommissionPercent + "</CommissionPercent>" +
                              "</Commission>");
                }
                sb.Append("</CommissionArray>");
            }
            inputModel.CommissionXml = sb.ToString();
            inputModel.EffectiveDate = model.EffectiveDate;
            inputModel.EffectiveToDate = model.EffectiveToDate;
            inputModel.ActionType = model.OrgSalesAgentId > 0 ? "Update" : "Add";
            inputModel.OrgSalesAgentId = model.OrgSalesAgentId??0;
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.RequestingUserId = user.UserId;
            _salesAgentService.UpdateOrgSalesAgent(ref inputModel);
            if (inputModel.MsgType != "OK")
                returnModel.IsError = true;

            returnModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return returnModel;
        }


        public CommonResponseModel GetSalesAgentTransactionSummaryPdf(int userId, DateTime? startDate, DateTime? endDate, string agentName = "")
        {
            var returnModel = new CommonResponseModel();
            var pdfHtml = "";
            var model = _salesAgentService.GetAgentCommissionTransactionSummaryForPDF(userId, startDate, endDate, agentName);
            pdfHtml = CommonHelper.RenderPartial("~/Areas/Admin/Views/SalesAgent/_AgentCommissionDetailPDF.cshtml", model);

            var guid = Guid.NewGuid();
            var fileName = string.Format("Agents_{0}.pdf", guid);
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

        public CommonResponseModel AddSalesAgent(SalesAgentAddViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            var inputModel = new SalesAgentAddModel { RequestingUserId = user.UserId,UserIds=model.UserIds};
            _salesAgentService.AddSalesAgent(ref inputModel);
            if (inputModel.MsgType != "OK")
                returnModel.IsError = true;
            returnModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return returnModel;
        }

        public CommonResponseModel DeleteSalesAgent(int UserId)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var returnModel = new CommonResponseModel();
            var inputModel = new SalesAgentDeleteModel();
            inputModel.IsDelete = true;
            inputModel.UserId = UserId;
            inputModel.RequestingUserId = user.UserId;
            inputModel.RequestingUserId = user.UserId;
            _salesAgentService.DeleteSalesAgent(ref inputModel);
            if (inputModel.MsgType != "OK")
                returnModel.IsError = true;
            returnModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            return returnModel;
        }

        public OrgSalesAgentPagination OrgSalesAgentGet(OrgSalesAgentGetViewModel model)
        {
            var user = _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name).Result;
            var inputModel = new OrgSalesAgentGetInputModel();
            inputModel.SalesAgentId = model.SalesAgentId??0;
            inputModel.ShowAll = model.ShowAll ?? 0;
            inputModel.PageNumber = model.PageNumber ?? 1;
            inputModel.PageSize = model.PageSize ?? 20;
            inputModel.OrganizationId = model.OrganizationId ?? 0;
            var data=_salesAgentService.OrgSalesAgentGet(inputModel);
            return data;
        }

        public OrgSalesAgentDetailModel OrgSalesAgentDetail(int orgSalesAgentId)
        {
            return _salesAgentService.OrgSalesAgentDetail(orgSalesAgentId);
            
        }
    }
}