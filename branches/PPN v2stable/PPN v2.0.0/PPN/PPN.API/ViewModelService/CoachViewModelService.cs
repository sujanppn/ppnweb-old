using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Coach;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.Service.Coach;


namespace PPN.API.ViewModelService
{
    public interface ICoachViewModelService
    {
        CommonResponseModel GetEventCoachCalendar(EventCoachCalendarViewModel model);
        CommonResponseModel GetEventSignedUpCount(Int64 eventMetaId);
    }

    public class CoachViewModelService : ICoachViewModelService
    {
        
        private readonly CustomUserManager _userManager;
        private readonly ICoachCalendarService _coachCalendarService;

        public CoachViewModelService(ICoachCalendarService coachCalendarService)
        {
            _userManager = Startup.UserManagerFactory();
            _coachCalendarService = coachCalendarService;
        }
        public CommonResponseModel GetEventCoachCalendar(EventCoachCalendarViewModel model)
        {
            var outputModel = new CommonResponseModel();
            var user =  _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var paramModel = new EventCoachCalendarParamModel();
            paramModel.CoachIds = model.CoachIds;
            paramModel.SeasonIds = model.SeasonIds;
            paramModel.LocationId = model.LocationId;
            paramModel.LocationName = model.LocationName;
            paramModel.OrganizationId = model.OrganizationId;
            paramModel.RequestingUserId = user.UserId;
            paramModel.StartDate = model.StartDate;
            paramModel.EndDate = model.EndDate;
            paramModel.TimezoneIdentifier = model.TimezoneIdentifier;
            paramModel.EventCoachOnly = model.EventCoachOnly;

            var _response = _coachCalendarService.GetEventCoachCalendar(paramModel);
            outputModel.Data = _response;
            outputModel.IsError = false;

            return outputModel;
        }

        public CommonResponseModel GetEventSignedUpCount(Int64 eventMetaId)
        {
            var outputModel = new CommonResponseModel();
            var _response = _coachCalendarService.GetEventSignedUpCount(eventMetaId);
            outputModel.Data = _response;
            outputModel.IsError = false;

            return outputModel;

        }
    }
}