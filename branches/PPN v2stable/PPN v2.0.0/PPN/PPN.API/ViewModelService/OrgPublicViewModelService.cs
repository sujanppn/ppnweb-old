using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Scheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Configuration;

namespace PPN.API.ViewModelService
{
    public interface IOrgPublicViewModelService
    {
        OrganizationInfoModel GetOrgPublicInfo(string ppnDomain, int? orgId, Int64? eventMetaId);
        CommonResponseModel GetPublicEventList(PublicEventListParamViewModel model);
    }

    public class OrgPublicViewModelService : IOrgPublicViewModelService
    {
        private readonly IOrgPublicService _orgPublicService;

        public OrganizationInfoModel GetOrgPublicInfo(string ppnDomain, int? orgId, Int64? eventMetaId)
        {
            var rooturl = WebConfigurationManager.AppSettings["ApiURL"];
            var data = _orgPublicService.GetOrgPublicInfo(ppnDomain, orgId, eventMetaId, rooturl);
            //if (!string.IsNullOrEmpty(data.EventImage))
            //    data.EventImage = WebConfigurationManager.AppSettings["ApiURL"] + data.EventImage;
            return data;
        }
        public OrgPublicViewModelService(IOrgPublicService orgPublicService)
        {
            _orgPublicService = orgPublicService;
        }
        public CommonResponseModel GetPublicEventList(PublicEventListParamViewModel model)
        {
            var param = new PublicEventListFilterParametersModel()
            {
                EndDate = model.FilterByEndDate,
                EventStatusId = null,
                EventTitle = model.FilterByTitle,
                EventTypeId = null,
                EventTypeName = null,
                IsEvaluation = model.FilterByEvaluation,
                OwnerOrganizationId = model.OrgId,
                PageNumber = 1,
                PageSize = 100,
                PPNDomain = model.PPNDomain,
                ProgramType = model.ProgramType,
                SeasonIds = string.Empty,
                ShowAll = true,
                SportsId = null,
                StartDate = model.FilterByStartDate,
                TimeZoneIdentifier = model.UserTimezone,
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"] ,
                LocationId = model.LocationId
            };
            var result = new CommonResponseModel();
            result.Data = _orgPublicService.GetPublicEventList(param);
            return result;
        }
    }
}