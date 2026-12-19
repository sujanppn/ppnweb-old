using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using PPN.Service.Scheduler;
using System;
using System.Globalization;

namespace PPN.API.ViewModelService
{
    public interface ILocationViewModelService
    {
        CommonResponseModel GetLocationsOfOrganization(long organizationId, string searchText, bool showAllLocation);

        CommonResponseModel GetLocationByLocationId(long locationId, bool replaceFee);
        CommonResponseModel LocationUpdate(LocationViewModel model);

        CommonResponseModel LocationDelete(int LocationId);
        CommonResponseModel GetOrgEventLocationList(int organizationId);

    }
    public class LocationViewModelService : ILocationViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly ILocationService _locationService;

        public LocationViewModelService(ILocationService locationService)
        {
            _userManager = Startup.UserManagerFactory();
            _locationService = locationService;
        }

        public CommonResponseModel GetLocationsOfOrganization(long organizationId, string searchText, bool showAllLocation)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _locationService.GetLocations(organizationId, searchText, showAllLocation);
            var returnmodel = new CommonResponseModel();

            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel GetLocationByLocationId(long locationId, bool replaceFee)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _locationService.GetLocationByLocationId(locationId, user.UserId, replaceFee);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            //throw new NotImplementedException();
            return returnmodel;
        }

        public CommonResponseModel LocationUpdate(LocationViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.LocationId == 0)
            {
                model.ActionType = "ADD";
            }
            else if (model.LocationId > 0)
            {
                model.ActionType = "UPDATE";
            }

            var _openingHour = DateTime.ParseExact(model.OpeningHour, "hh:mm tt", CultureInfo.InvariantCulture);
            var _closingHour =DateTime.ParseExact(model.ClosingHour, "hh:mm tt", CultureInfo.InvariantCulture);
            var data = new LocationSaveInputModel
            {
                ActionType = model.ActionType,
                LocationId = model.LocationId,
                OrganizationId = model.OrganizationId,
                LocationName = model.LocationName,
                //Longitude = model.Longitude,
                //Latitude = model.Latitude,
                //Links = model.Links,
                Notes = model.Notes,

                Url = model.Url,
                Street1 = model.Street1,
                Street2 = model.Street2,
                City = model.City,
                StateId = model.StateId,

                CountryId = model.CountryId,
                ZipCode = model.ZipCode,

                TimeZone = model.TimeZone,
                OpeningHour = _openingHour.TimeOfDay,
                ClosingHour = _closingHour.TimeOfDay,
                AllowStation = model.AllowStation,
                FeePerThirtyMinutes = model.FeePerThirtyMinutes,
                FeePerDay = model.FeePerDay,

                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = 0
            };
            _locationService.SaveLocation(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }

        public CommonResponseModel LocationDelete(int LocationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

           
            var data = new LocationDeleteModel
            {
                ActionType = "DELETE",
                LocationId = LocationId,
                OrganizationId = 0,
                LocationName = "",
                Notes="",
                MsgText = "",
                MsgType = "",
                ReturnPrimaryID = 0
            };
            _locationService.DeleteLocation(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            returnmodel.Data = data.ReturnPrimaryID;
            return returnmodel;
        }
        public CommonResponseModel GetOrgEventLocationList(int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _locationService.GetOrgEventLocationList(organizationId, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
    }
}