using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Discount;
using PPN.Service.Discount;

namespace PPN.API.ViewModelService
{
    public interface IDiscountViewModelService
    {
        CommonResponseModel OrgDiscountUpdate(OrgDiscountInputViewModel model);
        CommonResponseModel OrgDiscountGet(OrgDiscountGetViewModel model);
        CommonResponseModel DiscountAppliedToEvent(DiscountAppliedToEventInputViewModel model);
        CommonResponseModel DiscountAppliedToEventGet(DiscountAppliedToEventGetViewModel model);

        CommonResponseModel DiscountUsageHistoryGet(DiscountAppliedToEventGetViewModel model);
    }
    public class DiscountViewModelService : IDiscountViewModelService
    {
        private readonly IDiscountService _discountService;
        private readonly CustomUserManager _userManager;

        public DiscountViewModelService(IDiscountService discountService)
        {
            _userManager = Startup.UserManagerFactory();
            _discountService = discountService;
        }
        public CommonResponseModel OrgDiscountUpdate(OrgDiscountInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new DiscountUpdateInput();
            data.ActionType = model.DiscountId > 0 ? "UPDATE" : "ADD";

            data.OrganizationId = model.OrganizationId;
            data.LimitationTimes = model.LimitationTimes;
            data.DiscountAmount = model.DiscountAmount;
            data.CouponCode = model.CouponCode;
            data.DiscountId = model.DiscountId;
            data.DiscountTypeId = model.DiscountTypeId;
            data.DiscountName = model.DiscountName;
            data.DiscountPercentage = model.DiscountPercentage;
            data.EffectiveDate = model.EffectiveDate;
            data.EffectiveToDate = model.EffectiveToDate;
            data.UsePercentage = model.UsePercentage;
            data.RequestingUserId = user.UserId;
            data.MaximumDiscountAmount = model.MaximumDiscountAmount;
            data.RequiresCouponCode = true;
            _discountService.DiscountUpdate(ref data);
            var outputModel = data.MsgType == "ERROR" ? new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true } : new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = false ,Data = data.ReturnPrimaryID};
            return outputModel;
        }

        public CommonResponseModel OrgDiscountGet(OrgDiscountGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new DiscountGetInputModel();
            data.OrganizationId = model.OrganizationId;
            data.CouponCode = model.CouponCode;
            data.DiscountId = model.DiscountId;
            data.DiscountName = model.DiscountName;
            data.RequestingUserId = user.UserId;
            data.PageNumber = model.PageNumber;
            data.PageSize = model.PageSize;
            data.ShowAll = model.ShowAll;
            data.ActiveDiscountOnly = model.ActiveDiscountOnly;
            data.DiscountTypeLookupName = model.DiscountTypeLookupName;
            var results=_discountService.DiscountGet(data);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } }, IsError = false, Data = results };
            return outputModel;
        }

        public CommonResponseModel DiscountAppliedToEvent(DiscountAppliedToEventInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new DiscountAppliedToEventsInput();
            data.RequestingUserId = user.UserId;
            data.EventMetaId = model.EventMetaId;
            data.DiscountIds = string.Join(",", model.DiscountIds);
            _discountService.DiscountAppliedToEvent(ref data);
            var outputModel = data.MsgType == "ERROR" ? new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = true } : new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = false };
            return outputModel;
        }

        public CommonResponseModel DiscountAppliedToEventGet(DiscountAppliedToEventGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new DiscountAppliedToEventsGet();
            data.DiscountId = model.DiscountId;
            data.EventMetaId = model.EventMetaId;
            data.RequestingUserId = user.UserId;
            data.PageNumber = model.PageNumber;
            data.PageSize = model.PageSize;
            data.ShowAll = 0;
            var results = _discountService.DiscountAppliedToEventsGet(data);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } }, IsError = false, Data = results };
            return outputModel;
        }

        public CommonResponseModel DiscountUsageHistoryGet(DiscountAppliedToEventGetViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new DiscountUsageHistoryGetInput();
            data.DiscountId = model.DiscountId;
            data.EventMetaId = model.EventMetaId;
            data.RequestingUserId = user.UserId;
            data.PageNumber = model.PageNumber;
            data.PageSize = model.PageSize;
            data.ShowAll = 0;
            var results = _discountService.DiscountUsageHistoryGet(data);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "" } }, IsError = false, Data = results };
            return outputModel;
        }
    }

     
}