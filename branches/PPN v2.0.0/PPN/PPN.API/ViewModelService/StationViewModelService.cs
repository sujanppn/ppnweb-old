using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.Reservation;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Service.Reservation;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.IO;
using System.Threading;
using System.Web;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.API.Models.Kendoui;

namespace PPN.API.ViewModelService
{
    /// <summary>
    /// Interface for StationViewModel Service
    /// </summary>
    public interface IStationViewModelService
    {
        CommonResponseModel GetStationTypeSelectList(int stationTypeId = 0);
        CommonResponseModel GetStationTypeSelectList(object byId, string searchBy = "");
        CommonResponseModel StationTypeUpdate(StationTypeViewModel model);
        CommonResponseModel GetAllStationDetail(StationParamViewModel model);
        CommonResponseModel GetStationResourceList(StationParamViewModel model);
        CommonResponseModel GetStationDetail(Int64 stationId);
        CommonResponseModel StationUpdate(StationViewModel model);
        CommonResponseModel StationDelete(Int64 stationId);
        string GetStationName(Int64 stationId);
    }

    /// <summary>
    /// Implementation of StationViewModel Service
    /// </summary>
    public class StationViewModelService : IStationViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IStationService _stationService;
        public StationViewModelService(IStationService stationService)
        {
            _userManager = Startup.UserManagerFactory();
            _stationService = stationService;
        }
        public CommonResponseModel GetStationTypeSelectList(int stationTypeId = 0)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _stationService.GetStationTypeSelectList(stationTypeId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public CommonResponseModel StationTypeUpdate(StationTypeViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var data = new StationTypeSaveInputModel();
            data.ActionType = model.StationTypeId == 0 ? "Create" : "Update";
            data.StationTypeId = model.StationTypeId;
            data.StationTypeName = model.StationTypeName;
            data.LookupName = "STATIONTYPE";
            data.IsActive = true;

            _stationService.StationTypeUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetStationDetail(Int64 stationId)
        {
            var data = _stationService.GetStationDetail(stationId);
            var returnmodel = new CommonResponseModel();
            if (!string.IsNullOrEmpty(data.ImagePath)) {
                data.ImagePath = ConfigurationManager.AppSettings["ApiURL"] + data.ImagePath;
            }

            if (!string.IsNullOrEmpty(data.ThumbnailPath)) {
                data.ThumbnailPath = ConfigurationManager.AppSettings["ApiURL"] + data.ThumbnailPath;
            }
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public CommonResponseModel StationUpdate(StationViewModel model)
        {
            var data = new StationSaveInputModel();

            DateTime dtOpeningHour =  DateTime.ParseExact(model.OpeningHour, "hh:mm tt", CultureInfo.InvariantCulture);
            DateTime dtClosingHour = DateTime.ParseExact(model.ClosingHour, "hh:mm tt", CultureInfo.InvariantCulture);

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            data.RequestingUserId = user.UserId;
            data.ActionType = model.StationId == 0 ? "Create" : "Update";
            data.StationId = model.StationId;
            data.StationName = model.StationName;
            data.LocationId = model.LocationId;
            data.OpeningHour = dtOpeningHour.TimeOfDay;
            data.ClosingHour = dtClosingHour.TimeOfDay;
            data.IsPublic = model.IsPublic ?? false;
            data.StationTypeId = model.StationTypeId;
            data.FeePerThirtyMinutes = model.FeePerThirtyMinutes;
            data.Description = model.Description;
            data.IsActive = model.IsActive ?? true;
            data.OrganizationId = model.OrganizationId;
            data.StationTimeZone = model.StationTimeZone;
            data.StationImageRemove = model.StationImageRemove ?? false;

            var stationImageHasValue = !string.IsNullOrEmpty(model.ImageFile);
            // Case: Remove event Image
            if (model.StationId > 0 && (data.StationImageRemove == true || stationImageHasValue))
            {
                var stationInfo = _stationService.GetStationDetail(model.StationId);
                var stationImageOldPath = HttpContext.Current.Server.MapPath("~") + stationInfo.ImagePath;
                var stationThumbnailOldPath = HttpContext.Current.Server.MapPath("~") + stationInfo.ThumbnailPath;
                if (File.Exists(stationImageOldPath))
                {
                    File.Delete(stationImageOldPath);
                }
                if (File.Exists(stationThumbnailOldPath)) {
                    File.Delete(stationThumbnailOldPath);
                }
                data.ImagePath = string.Empty;
            }
            // Case: Add/Update Image
            if (stationImageHasValue)
            {
                var fileName = string.Format("{0}.jpg", Guid.NewGuid());
                var stationImageFile = UtilityHelpers.ConvertToImage(model.ImageFile);
                var thumbnail = stationImageFile.GetThumbnailImage(32, 32, () => false, IntPtr.Zero);

                var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId + "//Stations";
                var phyThumbnailLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId + "//Stations//Thumbnails";
                
                if (!Directory.Exists(phyImageLocation))
                {
                    Directory.CreateDirectory(phyImageLocation);
                }
                stationImageFile.Save(phyImageLocation + "//" + fileName);

                if (!Directory.Exists(phyThumbnailLocation))
                {
                    Directory.CreateDirectory(phyThumbnailLocation);
                }
                thumbnail.Save(phyThumbnailLocation + "//" + fileName);

                data.ImagePath = "/Organization/" + model.OrganizationId + "/Stations/" + fileName;
                data.ThumbnailPath = "/Organization/" + model.OrganizationId + "/Stations/Thumbnails/" + fileName;
            }

            _stationService.StationUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetAllStationDetail(StationParamViewModel model)
        {
            var input = new StationParamModel();
            input.OrganizationId = model.OrganizationId;
            input.LocationId = model.LocationId;
            input.ShowDeleted = model.ShowDeleted ?? false;
            input.SearchText = !string.IsNullOrEmpty(model.SearchText) ? model.SearchText : string.Empty;
            input.Page = model.Page ?? 1;
            input.PageSize = model.PageSize ?? 20;
            input.Field = !string.IsNullOrEmpty(model.Field) ? model.Field : string.Empty;
            input.Dir = !string.IsNullOrEmpty(model.Dir) ? model.Dir : string.Empty;
            input.ShowAll = model.ShowAll ?? false;
            input.IsActive = model.IsActive;
            input.RootUrl = ConfigurationManager.AppSettings["ApiURL"];
            input.IsPublic = model.IsPublic;
            var data = _stationService.GetAllStationDetail(input);

            if (data.Pagination == null)
                data.Pagination = new Pagination { TotalRecords = data.Stations.Count };

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public CommonResponseModel StationDelete(Int64 stationId)
        {
            var data = new StationSaveInputModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            data.RequestingUserId = user.UserId;
            data.ActionType = "Delete";
            data.StationId = stationId;

            var stationInfo = _stationService.GetStationDetail(stationId);

            if (!string.IsNullOrEmpty(stationInfo.ImagePath)) {
                var stationImageOldPath = HttpContext.Current.Server.MapPath("~") + stationInfo.ImagePath;
                if (File.Exists(stationImageOldPath))
                {
                    File.Delete(stationImageOldPath);
                }
            }

            if (!string.IsNullOrEmpty(stationInfo.ThumbnailPath))
            {
                var stationThumbnailOldPath = HttpContext.Current.Server.MapPath("~") + stationInfo.ThumbnailPath;
                if (File.Exists(stationThumbnailOldPath))
                {
                    File.Delete(stationThumbnailOldPath);
                }
            }
            data.ImagePath = string.Empty;
            data.ThumbnailPath = string.Empty;

            _stationService.StationUpdate(ref data);
            var returnmodel = new CommonResponseModel();
            if (data.MsgType != "OK")
                returnmodel.IsError = true;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return returnmodel;
        }

        public CommonResponseModel GetStationResourceList(StationParamViewModel model)
        {
            var input = new StationParamModel();
            input.OrganizationId = model.OrganizationId;
            input.LocationId = model.LocationId;
            input.ShowDeleted = model.ShowDeleted ?? false;
            input.SearchText = !string.IsNullOrEmpty(model.SearchText) ? model.SearchText : string.Empty;
            input.Page = model.Page ?? 1;
            input.PageSize = model.PageSize ?? 20;
            input.Field = !string.IsNullOrEmpty(model.Field) ? model.Field : string.Empty;
            input.Dir = !string.IsNullOrEmpty(model.Dir) ? model.Dir : string.Empty;
            input.ShowAll = model.ShowAll ?? false;
            input.IsActive = model.IsActive;

            var data = _stationService.GetAllStationDetail(input);

            if (data.Pagination == null)
                data.Pagination = new Pagination { TotalRecords = data.Stations.Count };

            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data.Stations;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }

        public string GetStationName(Int64 stationId)
        {
            var data = _stationService.GetStationDetail(stationId);
            return data.StationName;
        }


        public CommonResponseModel GetStationTypeSelectList(object byId, string searchBy = "")
        {               
            var data = _stationService.GetStationTypeSelectList(byId, searchBy);;
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "Ok", Value = "Success" } };
            return returnmodel;
        }
    }
}