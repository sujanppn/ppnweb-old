using PPN.API.ViewModel;
using PPN.Service.Organization;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using PPN.Entities.StoredProcedures.Models.Org;

namespace PPN.API.ViewModelService
{
    public interface IOrgPaymentSettingViewModelService
    {
        CommonResponseModel GetOrgPaymentSetting(int orgId);
        CommonResponseModel SaveOrgPaymentSetting(OrgPaymentSettingViewModel model);
        CommonResponseModel DeleteOrgPaymentSetting(int orgPaymentSettingId);
    }
    public class OrgPaymentSettingViewModelService : IOrgPaymentSettingViewModelService
    {
        private readonly IOrganizationService _organizationService;
        private readonly CustomUserManager _userManager;

        public OrgPaymentSettingViewModelService(IOrganizationService organizationService)
        {
            _organizationService = organizationService;
            _userManager = Startup.UserManagerFactory();
        }
        public CommonResponseModel GetOrgPaymentSetting(int orgId)
        {
            var data = _organizationService.GetOrgPaymentSetting(orgId);
            var returnModel = new CommonResponseModel();
            returnModel.Data = data;
            returnModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "success" } };
            return returnModel;
        }

        public CommonResponseModel SaveOrgPaymentSetting(OrgPaymentSettingViewModel model)
        {
            var input = new OrgPaymentSetting_UpdateInput
            {
                OrgPaymentSettingId = model.OrgPaymentSettingId,
                ActionType = model.OrgPaymentSettingId == 0 ? "ADD" : "UPDATE",
                OrganizationId = model.OrganizationId,
                CreditCardFeesByInvitee = model.CreditCardFeesByInvitee,
                TransactionFeesByInvitee = model.TransactionFeesByInvitee,
                EnableCashNCheque = model.EnableCashNCheque,
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveOrgPaymentSetting(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel DeleteOrgPaymentSetting(int orgPaymentSettingId)
        {
            var input = new OrgPaymentSetting_UpdateInput
            {
                OrgPaymentSettingId = orgPaymentSettingId,
                ActionType = "DELETE",
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = ""
            };

            _organizationService.SaveOrgPaymentSetting(ref input);
            var returnmodel = new CommonResponseModel();
            if (input.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } };
            returnmodel.Data = input.ReturnPrimaryID;
            return returnmodel;
        }
    }
}