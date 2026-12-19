using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.OrgOccasion;
using PPN.Service.Common;
using PPN.Service.OrgOccasion;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web;

namespace PPN.API.ViewModelService
{
    /// <summary>
    /// Interface for OrgOccasion
    /// </summary>
    public interface IOrgOccasionViewModelService
    {
        CommonResponseModel GerOrgOccasionList(OrgOccasion_InputViewModel model);
        CommonResponseModel UpdateOrgOccasion(OrgOccasion_UpdateViewModel model);
        CommonResponseModel CopyOrgOccasionCalendar(CopyOrgOccasion_InputViewModel model);
        CommonResponseModel DeleteOrgOccasion(int orgOccasionId);
    }

    /// <summary>
    /// View Model Service for OrgOccasion
    /// </summary>
    public class OrgOccasionViewModelService : IOrgOccasionViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IOrgOccasionService _orgOccasionService;

        public OrgOccasionViewModelService(IOrgOccasionService orgOccasionService)
        {
            _userManager = Startup.UserManagerFactory();
            _orgOccasionService = orgOccasionService;
        }

        public CommonResponseModel GerOrgOccasionList(OrgOccasion_InputViewModel model)
        {
            var input = new OrgOccasion_SpInputGetModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            input.OrganizationId = model.OrganizationId;
            input.OccasionName = model.OccasionName;
            input.StartDate = model.StartDate;
            input.EndDate = model.EndDate;
            input.RequestingUserId = user.UserId;

            var data = _orgOccasionService.GetOrgOccasionList(input);

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
        
        public CommonResponseModel UpdateOrgOccasion(OrgOccasion_UpdateViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            if (model.OrgOccasionId == 0)
            {
                model.OrgOccasionId = null;
            }

            var inputModel = new OrgOccasion_SpInputUpdateModel();
            inputModel.OrgOccasionId = model.OrgOccasionId;
            inputModel.OccasionName = model.OccasionName;
            inputModel.StartDate = model.StartDate;
            inputModel.EndDate = model.EndDate;
            inputModel.IsHoliday = model.IsHoliday;
            inputModel.ColorCode = model.ColorCode;
            inputModel.Description = model.Description;
            inputModel.RequestingUserId = user.UserId;
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.MsgType = "";
            inputModel.MsgText = "";
            inputModel.ReturnPrimaryID = "";

            _orgOccasionService.OrgOccasionUpdate(ref inputModel);

            if (inputModel.MsgType == "ERROR")
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = inputModel.MsgText });
            }
            else
            {
                outputModel.Data = inputModel.ReturnPrimaryID;
                outputModel.IsError = false;
                outputModel.Message.Add(new KeyValue()
                {
                    Key = "",
                    Value = inputModel.MsgText
                });
            }
            return outputModel;
        }

        public CommonResponseModel CopyOrgOccasionCalendar(CopyOrgOccasion_InputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            var inputModel = new OrgOccasion_SpCopyInputModel();
            inputModel.FromYear = model.FromYear;
            inputModel.ToYear = model.ToYear;
            inputModel.RequestingUserId = user.UserId;
            inputModel.OrganizationId = model.OrganizationId;
            inputModel.MsgType = "";
            inputModel.MsgText = "";

            _orgOccasionService.OrgOccasionCopyCalendar(ref inputModel);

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

        public CommonResponseModel DeleteOrgOccasion(int orgOccasionId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();

            try
            {
                _orgOccasionService.OrgOccasionDelete(orgOccasionId, user.UserId);
                outputModel.IsError = false;
            }
            catch (Exception ex)
            {
                outputModel.IsError = true;
                outputModel.Message.Add(new KeyValue() { Key = "", Value = ex.Message });
            }
            return outputModel;
        }

    }
}