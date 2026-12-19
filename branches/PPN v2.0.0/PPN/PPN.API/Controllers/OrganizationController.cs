using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data.Entity.Infrastructure;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Web.Configuration;
using System.Web.Http;
using System.Web.Http.ModelBinding;
using AutoMapper;
using Elmah;
using Microsoft.AspNet.Identity;
using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Models.Kendoui;
using PPN.API.Models.Messages;
using PPN.API.Models.Organization;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Core;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Contract;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Service;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using OrganizationInfoModel = PPN.API.Models.Organization.OrganizationInfoModel;
using PPN.API.ViewModel.Organization;
using WebApi.OutputCache.V2;
using PPN.Service.Partner;
using PPN.Entities.Models.Partner;
using PPN.API.ViewModelService.Notification;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Service.License;

namespace PPN.API.Controllers
{
    [Authorize]
    [RoutePrefix("api/organization")]
    public class OrganizationController : BaseApiController
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrganizationManagementService _organizationManagementService;
        private readonly IOrgDesignationService _orgDesignationService;
        private readonly CustomUserManager _userManager;
        private readonly IOrgSeasonService _orgSeasonService;
        private readonly IPartnerService _partnerService;
        private readonly IOrgSeasonTeamService _orgSeasonTeamService;
        private readonly IEventTickerService _eventTickerService;
        private readonly IDocSharedWithService _docSharedWithService;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IOrganizationCoachService _organizationCoachService;
        private readonly IEmailUnsubscribedService _emailUnsubscribedService;
        private readonly IGeneralFileViewModelService _generalFileViewModelService;
        private readonly ITaskService _taskService;
        private readonly IOrganizationManagementDetailService _organizationManagementDetailService;
        private readonly IRecruitingCoachService _recruitingCoachService;
        private readonly IOrganizationViewModelService _organizationViewModelService;
        private readonly IAddressService _addressService;
        private readonly IOrgGroupViewModelService _orgGroupViewModelService;
        private readonly IOrgPaymentSettingViewModelService _orgPaymentSettingViewModelService;
        private UserInfo _user;
        private readonly IQueuedEmailViewModelService _queuedEmailViewModelService;
        private readonly IOrgLeaderBoardViewModelService _orgLeaderBoardViewModelService;
        private readonly IUserInfoService _userInfoService;
        private readonly ILicenseService _orgLicenseService;
        private readonly IUserProfileService _userProfileService;
        private readonly IUserContactedPartnerService _userContactedPartnerService;
        private readonly IOrgMembershipNotificationViewModelService _orgMembershipNotificationViewModelService;
        private readonly ILicenseNotificationViewModelService _licenseNotificationViewModelService;

        #region Constructor
        public OrganizationController(IUnitOfWorkAsync unitOfWorkAsync, IOrganizationInfoService organizationInfoService, IOrganizationManagementService organizationManagementService,
            IOrgDesignationService orgDesignationService, IOrgSeasonService orgSeasonService, IOrgSeasonTeamService orgSeasonTeamService, IEventTickerService eventTickerService,
            IDocSharedWithService docSharedWithService, INotificationViewModelService notificationViewModelService, IMessageTemplateService messageTemplateService,
            IQueuedEmailService queuedEmailService, IOrganizationCoachService organizationCoachService, IEmailUnsubscribedService emailUnsubscribedService,
            IGeneralFileViewModelService generalFileViewModelService, ITaskService taskService, IOrganizationManagementDetailService organizationManagementDetailService,
            IRecruitingCoachService recruitingCoachService, IOrganizationViewModelService organizationViewModelService, IAddressService addressService, IOrgGroupViewModelService orgGroupViewModelService,
            ILicenseNotificationViewModelService licenseNotificationViewModelService, IPartnerService partnerService, ILicenseService orgLicenseService, IUserContactedPartnerService userContactedPartnerService, IOrgMembershipNotificationViewModelService orgMembershipNotificationViewModelService, IUserInfoService userInfoService, IUserProfileService userProfileService, IOrgPaymentSettingViewModelService orgPaymentSettingViewModelService, IQueuedEmailViewModelService queuedEmailViewModelService, IOrgLeaderBoardViewModelService orgLeaderBoardViewModelService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _organizationInfoService = organizationInfoService;
            _organizationManagementService = organizationManagementService;
            _orgDesignationService = orgDesignationService;
            _orgSeasonService = orgSeasonService;
            _orgSeasonTeamService = orgSeasonTeamService;
            _eventTickerService = eventTickerService;
            _docSharedWithService = docSharedWithService;
            _notificationViewModelService = notificationViewModelService;
            _messageTemplateService = messageTemplateService;
            _queuedEmailService = queuedEmailService;
            _organizationCoachService = organizationCoachService;
            _emailUnsubscribedService = emailUnsubscribedService;
            _generalFileViewModelService = generalFileViewModelService;
            _taskService = taskService;
            _organizationManagementDetailService = organizationManagementDetailService;
            _recruitingCoachService = recruitingCoachService;
            _organizationViewModelService = organizationViewModelService;
            _addressService = addressService;
            _userManager = Startup.UserManagerFactory();
            _orgGroupViewModelService = orgGroupViewModelService;
            _partnerService = partnerService;
            _queuedEmailViewModelService = queuedEmailViewModelService;
            _orgPaymentSettingViewModelService = orgPaymentSettingViewModelService;
            _orgLeaderBoardViewModelService = orgLeaderBoardViewModelService;
            _userInfoService = userInfoService;
            _userProfileService = userProfileService;
            _userContactedPartnerService = userContactedPartnerService;
            _orgMembershipNotificationViewModelService = orgMembershipNotificationViewModelService;
            _orgLicenseService = orgLicenseService;
            _licenseNotificationViewModelService = licenseNotificationViewModelService;

        }
        #endregion

        #region Org Info Save/Update and Add Edit Delete Org Mgmt
        [HttpGet]
        [Route("getinfo/{id}")]
        public async Task<IHttpActionResult> GetInfo(int id = 0)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var input = new OrgInfoGetInput { UserId = _user.UserId, OrganizationId = id };
            var model = _organizationInfoService.GetOrgInfo(input).LastOrDefault();
            if (model == null)
                return Ok();
            model.ProfilePhoto = !string.IsNullOrEmpty(model.ProfilePhoto) ? WebConfigurationManager.AppSettings["ApiURL"] + model.ProfilePhoto : null;
            model.BrandImage = !string.IsNullOrEmpty(model.BrandImage) ? WebConfigurationManager.AppSettings["ApiURL"] + model.BrandImage : null;

            return Ok(model);
        }

        [HttpGet]
        [Route("All/{organizationId}")]
        public async Task<HttpResponseMessage> All(int organizationId)
        {
            var response = new CommonResponseModel();
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var models = _organizationInfoService.GetMyHierarchicalOrgInfo(_user.UserId, organizationId);
            if (models != null && models.Any())
            {
                foreach (var model in models)
                {
                    if (!string.IsNullOrEmpty(model.ProfilePhoto))
                    {
                        model.ProfilePhoto = WebConfigurationManager.AppSettings["ApiURL"] + model.ProfilePhoto;
                    }
                    else
                    {
                        model.ProfilePhoto = null;
                    }
                }
            }
            response.Data = models;
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }
        [HttpGet]
        [Route("ParentLookup/{parentOrganizationId}/{currentOrganizationId}")]
        public async Task<HttpResponseMessage> ParentLookup(int parentOrganizationId, int currentOrganizationId = 0)
        {

            var response = new CommonResponseModel();
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var models = _organizationInfoService.GetOrganizationsSelectList(_user.UserId, parentOrganizationId, currentOrganizationId);
            if (models == null || models.Count == 0)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No data found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            response.Data = models;
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpGet]
        [Route("Parentables/{id}")]
        public async Task<HttpResponseMessage> Parentables(int id)
        {
            var response = new CommonResponseModel();
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var orgs = _organizationInfoService.GetOrgParentables(id);
            response.Data = orgs;
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }
        [HttpGet]
        [Route("GetCurrentUserRoles")]
        public async Task<IHttpActionResult> GetCurrentUserRoles()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var lookupJson = string.Empty;
            var outputModel = new CommonResponseModel();
            try
            {
                _organizationInfoService.GetCoachRoleListJson(ref lookupJson, user.UserId);
                var lookupJsonObj = JsonConvert.DeserializeObject(lookupJson);
                outputModel.Data = lookupJsonObj;
            }
            catch (Exception ex)
            {
                outputModel.Data = JsonConvert.DeserializeObject("{ \"ROLELIST\": []}");
            }
            outputModel.Message = new List<KeyValue>();
            return Ok(outputModel);
        }

        [HttpPost]
        [Route("saveinfo")]
        public async Task<IHttpActionResult> SaveInfo(OrganizationInfoModel model)
        {
            if (model == null)
            {
                var errorResult = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } }
                };
                return Content(HttpStatusCode.BadRequest, errorResult);
            }
            if (model.IsSubOrganization == true && model.ParentId <= 0)
            {
                ModelState.AddModelError("", "Please Select Parent Organization");
            }

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                OrganizationInfo currentOrgdata = null;
                if (model.OrganizationId > 0)
                {
                    if (!_organizationCoachService.IfUserIsAdmin(model.OrganizationId, user.UserId))
                    {
                        var errorResult = new CommonResponseModel();
                        errorResult.IsError = true;
                        errorResult.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid request" } };
                        return Content(HttpStatusCode.BadRequest, errorResult);
                    }
                    currentOrgdata = _organizationInfoService.GetById(model.OrganizationId);
                }

                var org = new OrganizationInfoUpdateModel
                {
                    ActionType = model.OrganizationId == 0 ? "ADD" : "UPDATE",
                    UserId = user.UserId,
                    OrganizationId = model.OrganizationId,
                    OrganizationTypeId = model.OrganizationTypeId ?? 0,
                    OrganizationName = model.OrganizationName,
                    PPNDomain = model.PPNDomain,
                    EmailAddress = model.EmailAddress,
                    TimeZone = model.TimeZone,
                    DefaultSportsId = model.SportsId ?? 0,
                    IsActive = true,
                    RequestingUserId = user.UserId,
                    Website = model.Website,
                    League = model.League,
                    GoverningOrganization = model.GoverningOrganization,
                    OrgIntroduction = model.OrgIntroduction,
                    OrgFooter = model.OrgFooter,
                    TaxID = model.TaxID,
                    PrimaryColor = model.PrimaryColor,
                    SecondaryColor = model.SecondaryColor,
                    AddressOf = "",
                    Address1 = model.StreetAdderss,
                    Address2 = model.StreetNumber,
                    City = model.City,
                    StateId = model.StateId ?? 0,
                    CountryId = model.CountryId ?? 0,
                    ZipCode = model.Zip,
                    PhoneNumber = model.PhoneNumber,
                    ParentId = model.ParentId,
                    ApartmentSuite = "",
                    ReturnPrimaryID = "",
                    MsgType = "",
                    MsgText = ""
                };
                string phyImageLocation;
                const string fileName = "profile.jpg";
                var profilePhotoHasValue = !string.IsNullOrEmpty(model.ProfilePhoto) && model.ProfilePhoto.Length > 1000;
                var brandImageHasValue = !string.IsNullOrEmpty(model.BrandImage) && model.BrandImage.Length > 1000;

                if (org.ActionType == "UPDATE" && profilePhotoHasValue)
                {
                    var profilePhotoFile = UtilityHelpers.ConvertToImage(model.ProfilePhoto);
                    phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId;
                    if (!Directory.Exists(phyImageLocation))
                    {
                        Directory.CreateDirectory(phyImageLocation);
                    }
                    profilePhotoFile.Save(phyImageLocation + "//" + fileName);
                    org.ProfilePhoto = "/Organization/" + model.OrganizationId + "/" + fileName;
                }
                var brandImage = Guid.NewGuid() + ".jpg";
                if (org.ActionType == "UPDATE" && brandImageHasValue)
                {
                    try
                    {
                        if (currentOrgdata != null && !string.IsNullOrEmpty(currentOrgdata.BrandImage))
                        {
                            var oldBrandImagePath = HttpContext.Current.Server.MapPath("~") + currentOrgdata.BrandImage;
                            if (File.Exists(oldBrandImagePath))
                            {
                                File.Delete(oldBrandImagePath);
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }

                    var brandImageFile = UtilityHelpers.ConvertToImage(model.BrandImage);
                    phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId;
                    if (!Directory.Exists(phyImageLocation))
                    {
                        Directory.CreateDirectory(phyImageLocation);
                    }
                    brandImageFile.Save(phyImageLocation + "//" + brandImage);
                    org.BrandImage = "/Organization/" + model.OrganizationId + "/" + brandImage;
                }
                _organizationInfoService.UpdateOrgInfo(ref org);
                if (org.MsgType == "OK")
                {
                    var id = org.ReturnPrimaryID;
                    if (org.ActionType == "ADD")
                    {
                        var lookupJson = string.Empty;
                        _organizationInfoService.GetCoachRoleListJson(ref lookupJson, user.UserId);
                        var lookupJsonObj = JsonConvert.DeserializeObject(lookupJson);
                        try
                        {
                            _queuedEmailViewModelService.NewOrganizationRegistration(Convert.ToInt32(org.ReturnPrimaryID), user);
                        }
                        catch (Exception ex)
                        {
                            ErrorSignal.FromCurrentContext().Raise(ex);
                        }

                        if (brandImageHasValue || profilePhotoHasValue)
                        {
                            if (profilePhotoHasValue)
                            {
                                var profilePhotoFile = UtilityHelpers.ConvertToImage(model.ProfilePhoto);
                                phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId;
                                if (!Directory.Exists(phyImageLocation))
                                {
                                    Directory.CreateDirectory(phyImageLocation);
                                }
                                profilePhotoFile.Save(phyImageLocation + "//" + fileName);
                                org.ProfilePhoto = "/Organization/" + model.OrganizationId + "/" + fileName;
                            }
                            if (brandImageHasValue)
                            {
                                var brandImageFile = UtilityHelpers.ConvertToImage(model.BrandImage);
                                phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//Organization//" + model.OrganizationId;
                                if (!Directory.Exists(phyImageLocation))
                                {
                                    Directory.CreateDirectory(phyImageLocation);
                                }
                                brandImageFile.Save(phyImageLocation + "//" + brandImage);
                                org.BrandImage = "/Organization/" + model.OrganizationId + "/" + brandImage;
                            }

                            org.ActionType = "UPDATE";
                            org.OrganizationId = Convert.ToInt32(id);
                            _organizationInfoService.UpdateOrgInfo(ref org);
                            if (org.MsgType == "OK")
                            {
                                return Ok(lookupJsonObj);
                            }
                        }
                        return Ok(lookupJsonObj);
                    }
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", org.MsgText);
                return BadRequest(modelStateDictionary);
            }

            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpGet]
        [Route("getdesignation")]
        public IEnumerable<SelectModel> GetDesignation()
        {
            var selectModellist = _orgDesignationService.Query(x => x.IsActive && x.DeletedDate == null).Select().Select(x => new SelectModel { Id = x.DesignationId, Value = x.DesignationName }).ToList();
            return selectModellist.OrderBy(x => x.Value);
        }

        [HttpGet]
        [Route("getmanagement/{organizationId}")]
        public IEnumerable<OrgManagementModel> GetManagement(int organizationId)
        {
            var data = _organizationManagementService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == organizationId)
                .Include(x => x.organizationManagementDetail)
                .Include(z => z.ReportTo)
                .Include(y => y.Designation).Select().ToList();
            var dataDesignations = _orgDesignationService.Query(x => x.IsActive && x.DeletedDate == null).Select().ToList();
            var list = new List<OrgManagementModel>();
            foreach (var item in data)
            {
                var mydata = new OrgManagementModel();
                var tempdesignation = "";
                var tempdesignationId = "";
                mydata.Email = item.Email;
                mydata.FullName = item.FullName;
                mydata.HomePhone = item.HomePhone;
                mydata.OfficePhone = item.OfficePhone;
                mydata.ManagementId = item.ManagementId;
                mydata.ReportToId = item.ReportToId;
                mydata.ReportTo = (item.ReportTo != null) ? item.ReportTo.FullName : "";
                mydata.OrganizationId = item.OrganizationId;
                if (item.DesignationId != null)
                {
                    mydata.Designation = item.Designation.DesignationName;
                    mydata.DesignationId = item.DesignationId.ToString();
                }
                else
                {
                    int count = 1;
                    foreach (var temp in item.organizationManagementDetail)
                    {
                        foreach (var designation in dataDesignations)
                        {
                            if (temp.DesignationId == designation.DesignationId)
                            {
                                if (count == 1)
                                {
                                    tempdesignation = designation.DesignationName;//temp.Designation.DesignationName;
                                    tempdesignationId = designation.DesignationId.ToString(); //temp.Designation.DesignationId.ToString();
                                }
                                else
                                {
                                    tempdesignation = tempdesignation + "/" + designation.DesignationName; ;
                                    tempdesignationId = tempdesignationId + "," + designation.DesignationId;
                                }
                            }
                        }
                        count++;
                    }
                    mydata.Designation = tempdesignation;
                    mydata.DesignationId = tempdesignationId;
                }
                list.Add(mydata);
            }

            return list;
        }

        [HttpGet]
        [Route("getreportto/{organizationId}")]
        public IEnumerable<SelectModel> GetReportTo(int organizationId)
        {
            var tempdata = _organizationManagementService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == organizationId)
                .Include(x => x.organizationManagementDetail)
                .Include(z => z.ReportTo)
                .Include(y => y.Designation).Select().ToList();
            var data = tempdata.Where(x => x.organizationManagementDetail.Any() || x.DesignationId != null).Select(item => new SelectModel
            {
                Id = item.ManagementId,
                Value = item.FullName
            }).ToList();
            return data;
        }

        [HttpGet]
        [Route("getmanagementbyId/{managementId}")]
        public OrgManagementModel GetManagementById(int managementId)
        {
            var item = _organizationManagementService.Query(x => x.IsActive && x.DeletedDate == null && x.ManagementId == managementId)
                .Include(y => y.Designation).Include(x => x.ReportTo).Select().FirstOrDefault();
            var dataOrgManagementDetail = _organizationManagementDetailService.Query().Include(x => x.Designation).Select().Where(x => x.ManagementId == managementId).ToList();
            if (item == null)
                return null;
            var data = new OrgManagementModel
            {
                Email = item.Email,
                FullName = item.FullName,
                HomePhone = item.HomePhone,
                OfficePhone = item.OfficePhone,
                ManagementId = item.ManagementId,
                OrganizationId = item.OrganizationId
            };
            if (item.DesignationId != null)
            {
                data.DesignationId = item.DesignationId.ToString();
                data.Designation = item.Designation.DesignationName;
            }
            else
            {
                var count = 0;
                foreach (var obj in dataOrgManagementDetail)
                {
                    if (count == 0)
                    {
                        data.DesignationId = obj.DesignationId.ToString();
                        data.Designation = obj.Designation.DesignationName;
                    }
                    else
                    {
                        data.DesignationId = data.DesignationId + ',' + obj.DesignationId;
                        data.Designation = data.Designation + '/' + obj.Designation.DesignationName;
                    }
                    count++;
                }
            }

            if (item.ReportTo == null) return data;
            data.ReportTo = item.ReportTo.FullName;
            data.ReportToId = item.ReportTo.ManagementId;
            return data;
        }

        [HttpPost]
        [Route("savemanagement")]
        public async Task<IHttpActionResult> SaveManagement(OrgManagementModel model)
        {

            if (!ModelState.IsValid) return BadRequest(ModelState);
            var tempOrgManagementDetailList = new List<OrganizationManagementDetail>();
            var tempDesignationIds = string.IsNullOrEmpty(model.DesignationId) ? null : model.DesignationId.Split(',');
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (model.ManagementId == 0)
            {
                var data = new OrganizationManagement
                {
                    HomePhone = model.HomePhone,
                    OfficePhone = model.OfficePhone,
                    Email = model.Email,
                    OrganizationId = model.OrganizationId,
                    DesignationId = null,
                    FullName = model.FullName
                };
                if (model.ReportToId != null && model.ReportToId > 0)
                {
                    data.ReportToId = model.ReportToId;
                }
                data.IsActive = true;
                data.CreatedBy = _user.UserId;
                data.OrganizationId = model.OrganizationId;
                data.CreatedDate = DateTime.UtcNow;
                _organizationManagementService.Insert(data);
                _unitOfWorkAsync.SaveChanges();
                if (tempDesignationIds != null)
                {
                    foreach (var item in tempDesignationIds)
                    {
                        var tempOrganizationManagementDetail = new OrganizationManagementDetail
                        {
                            ManagementId = data.ManagementId,
                            DesignationId = Convert.ToInt32(item),
                            CreatedBy = _user.UserId,
                            CreatedDate = DateTime.UtcNow

                        };
                        tempOrgManagementDetailList.Add(tempOrganizationManagementDetail);
                        _organizationManagementDetailService.Insert(tempOrganizationManagementDetail);
                    }
                    _unitOfWorkAsync.SaveChanges();
                }
            }
            else
            {
                var data = _organizationManagementService.Query(x => x.ManagementId == model.ManagementId).Select().FirstOrDefault();
                var tempManagementDetailData = _organizationManagementDetailService.Query(x => x.ManagementId == model.ManagementId).Select().ToList();
                if (data != null)
                {
                    if (tempManagementDetailData.Count() != 0)
                    {
                        foreach (var obj in tempManagementDetailData)
                            _organizationManagementDetailService.Delete(obj.OrgManagementDetailId);
                        _unitOfWorkAsync.SaveChanges();
                    }
                    data.HomePhone = model.HomePhone;
                    data.OfficePhone = model.OfficePhone;
                    data.Email = model.Email;
                    data.OrganizationId = model.OrganizationId;
                    data.DesignationId = null;
                    data.FullName = model.FullName;
                    if (model.ReportToId != null && model.ReportToId > 0)
                        data.ReportToId = model.ReportToId;
                    else data.ReportToId = null;
                    data.UpdatedBy = _user.UserId;
                    data.OrganizationId = model.OrganizationId;
                    data.UpdatedDate = DateTime.UtcNow;
                    _organizationManagementService.Update(data);
                    _unitOfWorkAsync.SaveChanges();
                    if (tempDesignationIds != null)
                    {
                        foreach (var item in tempDesignationIds)
                        {
                            var tempOrganizationManagementDetail = new OrganizationManagementDetail
                            {
                                ManagementId = data.ManagementId,
                                DesignationId = Convert.ToInt32(item),
                                CreatedBy = _user.UserId,
                                CreatedDate = DateTime.UtcNow
                            };
                            tempOrgManagementDetailList.Add(tempOrganizationManagementDetail);
                            _organizationManagementDetailService.Insert(tempOrganizationManagementDetail);
                        }
                        _unitOfWorkAsync.SaveChanges();
                    }
                }
            }
            return Ok();
        }

        [HttpDelete]
        [Route("deletemanagement/{organizationId}/{managementId}")]
        public async Task<IHttpActionResult> DeleteManagement(int organizationId, int managementId)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var model = _organizationManagementService.Query(x => x.DeletedDate == null && x.ManagementId == managementId && x.OrganizationId == organizationId).Select().FirstOrDefault();
            var tempManagementDetailData = _organizationManagementDetailService.Query(x => x.ManagementId == model.ManagementId).Select().ToList();
            if (model == null)
            {
                ModelState.AddModelError("", "No Data found!");
                return BadRequest(ModelState);
            }
            try
            {
                if (tempManagementDetailData.Count() != 0)
                {
                    foreach (var obj in tempManagementDetailData)
                        _organizationManagementDetailService.Delete(obj.OrgManagementDetailId);
                    _unitOfWorkAsync.SaveChanges();
                }
                await _organizationManagementService.DeleteAsync(model.ManagementId);
                return Ok();
            }
            catch (Exception ex)
            {
                if (ex is DbUpdateException)
                {
                    ModelState.AddModelError("", "Report to in use!!!. Please review and try again ");
                    return BadRequest(ModelState);
                }
                ModelState.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(ModelState);
            }
        }

        [HttpGet]
        [Route("GetOrgManagementHeirarchy/{organizationId}")]
        public IEnumerable<OrgManagementHeirarchy> GetOrgManagementHeirarchy(int organizationId)
        {
            var list = new List<OrgManagementHeirarchyFinal>();
            var orgManagements = _organizationManagementService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == organizationId)
                .Include(x => x.organizationManagementDetail)
                .Include(y => y.Designation).Select().ToList();
            var dataDesignations = _orgDesignationService.Query(x => x.IsActive && x.DeletedDate == null).Select().ToList();
            var tempList = new List<OrgManagementHeirarchy>();
            foreach (var item in orgManagements)
            {
                var tempdesignation = "";
                var tempdesignationId = "";
                var orgManagementHeirarchy = new OrgManagementHeirarchy();
                if (item.ReportTo != null)
                {
                    orgManagementHeirarchy.ReportToId = item.ReportToId;
                    orgManagementHeirarchy.ReportToName = item.ReportTo.FullName;
                    orgManagementHeirarchy.ReportToHomePhoneNo = item.ReportTo.HomePhone;
                    orgManagementHeirarchy.ReportToOfficePhoneNo = item.ReportTo.OfficePhone;
                    orgManagementHeirarchy.ReportToEmail = item.ReportTo.Email;
                    if (item.ReportTo.DesignationId != null)
                    {
                        orgManagementHeirarchy.ReportToDesigntionId = item.ReportTo.DesignationId.ToString();
                        orgManagementHeirarchy.ReportToDesignation = item.ReportTo.Designation.DesignationName;
                    }
                    else
                    {
                        var strList = GetDesignationForID(item.ReportToId ?? 0);
                        orgManagementHeirarchy.ReportToDesigntionId = strList[0];
                        orgManagementHeirarchy.ReportToDesignation = strList[1];
                        tempdesignationId = "";
                        tempdesignation = "";
                    }
                }
                orgManagementHeirarchy.ReporterManagementId = item.ManagementId;
                orgManagementHeirarchy.ReporterFullName = item.FullName;
                orgManagementHeirarchy.ReporterHomePhoneNo = item.HomePhone;
                orgManagementHeirarchy.ReporterOfficePhoneNo = item.OfficePhone;
                orgManagementHeirarchy.ReporterEmail = item.Email;
                orgManagementHeirarchy.DisplayOrder = item.DisplayOrder;
                if (item.DesignationId != null)
                {
                    orgManagementHeirarchy.ReporterDesigntionId = item.DesignationId.ToString();
                    orgManagementHeirarchy.ReporterDesignation = item.Designation.DesignationName;
                }
                else
                {
                    var strList = GetDesignationForID(item.ManagementId);
                    orgManagementHeirarchy.ReporterDesigntionId = strList[0];
                    orgManagementHeirarchy.ReporterDesignation = strList[1];
                }
                tempList.Add(orgManagementHeirarchy);
            }
            return tempList;
        }
        public List<string> GetDesignationForID(int id)
        {
            var tempdesignation = "";
            var tempdesignationId = "";
            var stringlist = new List<string>();
            var dataOrgManagementDetail = _organizationManagementDetailService.Query().Include(x => x.Designation).Select().Where(x => x.ManagementId == id).ToList();
            var count = 1;
            foreach (var temp in dataOrgManagementDetail)
            {
                if (count == 1)
                {
                    tempdesignation = temp.Designation.DesignationName;
                    tempdesignationId = temp.DesignationId.ToString();
                }
                else
                {
                    tempdesignation = tempdesignation + "/" + temp.Designation.DesignationName;
                    tempdesignationId = tempdesignationId + "," + temp.DesignationId;
                }
                count++;
            }
            stringlist.Add(tempdesignationId);
            stringlist.Add(tempdesignation);
            return stringlist;

        }

        [HttpGet]
        [Route("AdminCoachOrganizationGet/{orgId}")]
        public async Task<HttpResponseMessage> AdminCoachOrganizationGet(int orgId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var response = new CommonResponseModel();
            try
            {
                var model = _organizationInfoService.GetAdminCoachOrganization(orgId, user.UserId);
                response.Data = model;
                response.IsError = false;
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            catch (Exception ex)
            {
                response.Data = null;
                response.IsError = true;
                return Request.CreateResponse(HttpStatusCode.BadRequest, CommonHelper.ExceptionMessage());
            }
        }

        [HttpPost]
        [Route("MoveOrganizationCoach")]
        public async Task<HttpResponseMessage> MoveOrganizationCoach(OrganizationCoachMoveModel model)
        {
            var outputModel = new CommonResponseModel { IsError = true };
            if (!ModelState.IsValid)
            {
                ModelState.AddModelError("", "Invalid Model");
                outputModel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            model.MsgType = string.Empty;
            model.MsgText = string.Empty;
            _organizationInfoService.MoveCoachToOrganization(ref model);
            if (model.MsgType == "OK")
            {
                outputModel.IsError = false;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = model.MsgText } };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = model.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }
        #endregion
        #region OrgSeason
        [HttpGet]
        [Route("GetOrgContractType/{organizationId}/{activeOnly}")]
        public async Task<HttpResponseMessage> GetOrgContractType(int organizationId, bool activeOnly = false)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgContractType(organizationId, user.UserId, activeOnly);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetOrgContractType/{organizationId}/{activeOnly}/{userId}")]
        public async Task<HttpResponseMessage> GetOrgContractType(int organizationId, int userId, bool activeOnly = false)
        {
            if (userId == null || userId == 0)
            {
                var errorMessage = "Invalid request.";
                var response = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue { Key = "UserId", Value = errorMessage } }
                };
            }
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgContractTypeWithUsage(organizationId, user.UserId, userId, activeOnly);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetOrgContractTypeGetFile/{id}")]
        public async Task<HttpResponseMessage> GetOrgContractTypeGetFile(int id)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            var data = _organizationInfoService.GetOrgContractTypeDetail(id, user.UserId, ref msgType, ref msgText);
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returndata);
            }

            if (data != null)
            {
                var path = HttpContext.Current.Server.MapPath(data.ContractFile);
                path = _generalFileViewModelService.GetCopiedFile(path);
                var result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(path, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(data.ContractFile)
                };
                result.Content.Headers.ContentType =
                    new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            return Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");

        }


        [HttpPost]
        [Route("SaveOrgContractTypeWithFile")]
        public async Task<HttpResponseMessage> SaveOrgContractTypeWithFile()
        {
            var outputModel = new CommonResponseModel();

            if (!Request.Content.IsMimeMultipartContent())
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Unsupported Media Type" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;

            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                var relativePath = "~/OrgDocuments/temp/";
                var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
                var provider = GetMultipartProvider(userDocPath);
                var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);
                // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
                // so this is how you can get the original file name
                var originalFileName = GetDeserializedFileName(multiPartResult.FileData.First());
                //This is formData
                var model = (OrgContractTypeViewModel)GetFormData<OrgContractTypeViewModel>(multiPartResult);
                relativePath = "~/OrgDocuments/" + model.OrgId + "/ContractType";
                userDocPath = HttpContext.Current.Server.MapPath(relativePath);
                GetMultipartProvider(userDocPath);

                var allowedExtensions = new[] { ".pdf" };
                var extension = Path.GetExtension(originalFileName);
                if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
                {
                    File.Delete(multiPartResult.FileData.First().LocalFileName);
                    return Request.CreateResponse(HttpStatusCode.BadRequest, "File type is not allowed.");
                }
                // uploadedFileInfo object will give you some additional stuff like file length,
                // creation time, directory name, a few filesystem methods etc..
                var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
                uploadedFilePath = uploadedFileInfo.FullName;
                if (uploadedFileInfo.Length > 6291456) // file size should not be greater than 6 MB
                {
                    uploadedFileInfo.Delete();
                    return Request.CreateResponse(HttpStatusCode.BadRequest, "File size should not exceed 6 MB.");
                }
                var serverFileName = Guid.NewGuid() + extension;
                actualDocPath = userDocPath + "/" + serverFileName;
                uploadedFileInfo.CopyTo(actualDocPath, true);
                var data = new OrgContractTypeUpdateInput
                {
                    OrgId = model.OrgId,
                    ActionType = model.ContractTypeId == 0 ? "ADD" : "UPDATE",
                    IsActive = model.IsActive,
                    RequestingUserId = _user.UserId,
                    ContractFile = relativePath + "/" + serverFileName,
                    ContractTypeId = model.ContractTypeId,
                    Cost = model.Cost,
                    ContractName = model.ContractName
                };
                _organizationInfoService.SaveOrgContractType(ref data);
                if (data.MsgType == "OK")
                {
                    return Request.CreateResponse(HttpStatusCode.OK, outputModel);
                }
                uploadedFileInfo.Delete();

                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception ex)
            {

                if (File.Exists(uploadedFilePath))
                {
                    File.Delete(uploadedFilePath);
                }
                if (File.Exists(actualDocPath))
                {
                    File.Delete(actualDocPath);
                }
                ErrorSignal.FromCurrentContext().Raise(ex);
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.InternalServerError, outputModel);
            }

        }
        [HttpPost]
        [Route("SaveOrgContractType")]
        public async Task<HttpResponseMessage> SaveOrgContractType(OrgContractTypeViewModel model)
        {
            var outputModel = new CommonResponseModel();
            if (model == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgContractTypeUpdateInput
            {
                OrgId = model.OrgId,
                ActionType = model.ContractTypeId == 0 ? "ADD" : "UPDATE",
                IsActive = model.IsActive,
                RequestingUserId = _user.UserId,
                ContractTypeId = model.ContractTypeId,
                Cost = model.Cost,
                ContractName = model.ContractName
            };
            _organizationInfoService.SaveOrgContractType(ref data);
            if (data.MsgType == "OK")
            {
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }

        [HttpDelete]
        [Route("DeleteSaveOrgContractType/{contractTypeId}")]
        public async Task<HttpResponseMessage> DeleteSaveOrgContractType(int contractTypeId)
        {
            var outputModel = new CommonResponseModel();

            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgContractTypeUpdateInput
            {
                ActionType = "DELETE",
                RequestingUserId = _user.UserId,
                ContractTypeId = contractTypeId
            };
            _organizationInfoService.SaveOrgContractType(ref data);
            if (data.MsgType == "OK")
            {
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }
        [HttpGet]
        [Route("getcurrentorgseason/{organizationId}")]
        public async Task<HttpResponseMessage> GetCurrentOrgSeason(int organizationId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(organizationId, user.UserId, "CURRENT");
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }
        [HttpGet]
        [Route("getpastorgseason/{organizationId}")]
        public async Task<HttpResponseMessage> GetPastOrgSeason(int organizationId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(organizationId, user.UserId, "PAST");
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("getcurrentfutureorgseason/{organizationId}")]
        public async Task<HttpResponseMessage> GetCurrentFutureOrgSeason(int organizationId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(organizationId, user.UserId, "CURRENT,FUTURE");
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetOrgSeasonsPublic/{organizationCode}")]
        public async Task<HttpResponseMessage> GetOrgSeasonsPublic(string organizationCode)
        {
            var outputModel = new CommonResponseModel();
            outputModel.Data = _organizationInfoService.GetOrgSeasonsPublic(organizationCode, "CURRENT,FUTURE");
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("getcurrentpastorgseason/{organizationId}")]
        public async Task<HttpResponseMessage> GetCurrentPastOrgSeason(int organizationId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(organizationId, user.UserId, "PAST,CURRENT");
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetOrgSeasonBySeasonState/{organizationId}/{seasonState}")]
        public async Task<HttpResponseMessage> GetOrgSeasonBySeasonState(int organizationId, string seasonState = "CURRENT")
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetOrgSeasonsBySeasonState(organizationId, user.UserId, seasonState);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetTeamSelectBySeasonId/{seasonId}")]
        public async Task<HttpResponseMessage> GetTeamSelectBySeasonId(int seasonId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new OrgSeasonTeamSelectInputModel();
            model.SeasonId = seasonId;
            model.RequestingUserId = user.UserId;
            model.ShowAll = true;
            model.RootURL = WebConfigurationManager.AppSettings["ApiURL"];
            outputModel.Data = _organizationInfoService.GetOrgSeasonTeamSelect(model);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }


        [HttpGet]
        [Route("GetApprovedTeamSelectBySeasonId/{seasonId}")]
        public async Task<HttpResponseMessage> GetApprovedTeamSelectBySeasonId(int seasonId)
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new OrgSeasonTeamSelectInputModel
            {
                SeasonId = seasonId,
                RequestingUserId = user.UserId,
                ShowAll = true,
                ShowApprovedOnly = true,
                RootURL = WebConfigurationManager.AppSettings["ApiURL"]
            };
            outputModel.Data = _organizationInfoService.GetOrgSeasonTeamSelect(model);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("getorgseason")]
        public async Task<HttpResponseMessage> GetOrgSeason([FromUri] OrgSeasonsParamModel param)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var outputModel = new CommonResponseModel();
            var query = _orgSeasonService.Queryable();
            query = query.Where(x => x.DeletedDate == null && x.OrganizationId == param.Id);

            var currentData = DateTime.UtcNow;
            if (param.Type == "PAST")
            {
                query = query.Where(x => x.SeasonEndDate < currentData);
            }
            else if (param.Type == "CURRENT")
            {
                query = query.Where(x => x.SeasonEndDate >= currentData);
            }
            query = query.OrderByDescending(x => x.SeasonId);



            var sort = new List<Sort>();
            var tempfield = "";
            switch (param.Field)
            {
                case "Season Name":
                    tempfield = "SeasonName";
                    break;
                case "Season Start":
                    tempfield = "SeasonStartDate";
                    break;
                case "Season End":
                    tempfield = "SeasonEndDate";
                    break;
                case "Register Start":
                    tempfield = "RegisterStartDate";
                    break;
                case "Register End":
                    tempfield = "RegisterEndDate";
                    break;
                case "Active":
                    tempfield = "IsActive";
                    break;
                default:
                    tempfield = "SeasonName";
                    break;
            }

            sort.Add(new Sort { Field = tempfield == "" ? "SeasonStartDate" : tempfield, Dir = param.Dir });
            var orgSeasons = query.AsQueryable().Sort(sort).ToList();
            if (param.Page == null || param.Page == 0)
                param.Page = 0;
            else
                param.Page = param.Page - 1;

            if (param.ShowAll != null && param.ShowAll == true)
            {
                outputModel.Data = orgSeasons.Select(Mapper.Map<OrgSeasonModel>);
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            var results = new PagedList<OrgSeason>(orgSeasons, param.Page ?? 0, param.PageSize ?? 10);
            var model = new OrgSeasonPaginationModel();
            model.Seasons = results.Select(Mapper.Map<OrgSeasonModel>);
            var pagination = new Pagination
            {
                PageNumber = results.PageIndex + 1,
                TotalRecords = results.TotalCount,
                TotalPages = results.TotalPages,
                PageSize = results.PageSize
            };
            model.Pagination = pagination;
            outputModel.Data = model;
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }
        [HttpPost]
        [Route("saveorgseason")]
        public async Task<HttpResponseMessage> SaveInfo(OrgSeasonModel model)
        {
            var outputModel = new CommonResponseModel();
            if (model == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new OrgSeasonUpdateInput
            {
                SeasonId = model.SeasonId,
                SeasonName = model.SeasonName,
                OrganizationId = model.OrganizationId,
                SeasonStartDate = model.SeasonStartDate,
                SeasonEndDate = model.SeasonEndDate,
                RegisterEndDate = model.RegisterEndDate,
                RegisterStartDate = model.RegisterStartDate,
                SeasonState = model.SeasonState,
                SeasonColor = model.SeasonColor,
                IsActive = model.IsActive,
                RequestingUserId = _user.UserId

            };
            data.ActionType = model.SeasonId == 0 ? "ADD" : "UPDATE";
            _organizationInfoService.SaveOrgSeason(ref data);
            if (data.MsgType == "OK")
            {
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);

        }

        [HttpPost]
        [Route("OrgSetupWizardValidate")]
        public async Task<HttpResponseMessage> OrgSetupWizardValidate(OrganizationSetupWizardOrganizationValidationModel model)
        {
            var outputModel = new CommonResponseModel();
            if (model == null)
            {
                outputModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            var isalreadeyexists = _organizationInfoService.Queryable().Any(x => x.OrganizationName == model.OrganizationName.Trim());
            if (isalreadeyexists)
            {
                ModelState.AddModelError("", "'" + model.OrganizationName + "' Organization already exists.");
            }
            if (ModelState.IsValid)
            {
                outputModel.IsError = false;
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
            outputModel.IsError = true;
            outputModel.Message = CommonHelper.GetModelStateError(ModelState);
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }



        [HttpPost]
        [Route("OrgSetupWizard")]
        public async Task<HttpResponseMessage> OrgSetupWizard(OrganizationSetupWizardViewModel model)
        {
            var outputModel = new CommonResponseModel();
            if (model == null)
            {
                outputModel = new CommonResponseModel
                {
                    IsError = true,
                    Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } }
                };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            outputModel = _organizationViewModelService.OrgSetupWizard(model);
            return Request.CreateResponse(outputModel.IsError ? HttpStatusCode.BadRequest : HttpStatusCode.OK, outputModel);
        }

        [HttpPost]
        [Route("AssignTeamLicenseToCoach")]
        public async Task<HttpResponseMessage> AssignTeamLicenseToCoach(AssignTeamLiceseToCoachViewModel model)
        {
            var outputModel = new CommonResponseModel();
            if (model == null)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid data" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            if (model.NumberOfTeamLicense == 0)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Number of teams value must be greater than zero" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            if (!ModelState.IsValid)
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetModelStateError(ModelState);
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = new AssignTeamLiceseToCoachInputModel
            {
                CoachUserId = model.CoachUserId,
                RequestingUserId = _user.UserId,
                NumberOfTeamLicense = model.NumberOfTeamLicense,
                OrganizationId = model.OrganizationId
            };
            _organizationInfoService.AssignTeamLicenseToCoach(ref data);
            if (data.MsgType == "OK")
            {
                if (data.ReturnTeamLicenseDetailId > 0)
                {
                    var inputmodel = new OrgLicenseBillGenerateModel { TeamLicenseDetailId = data.ReturnTeamLicenseDetailId };
                    _orgLicenseService.OrgLicenseBillGenerate(ref inputmodel);
                    if (inputmodel.MsgType == "OK")
                    {
                        // If during trial period, team license is increased then ReturnPrimaryID will be "TRIALPERIOD"
                        // After trial ends, it will return OrgLicenseBillId
                        if (inputmodel.ReturnPrimaryID == "TRIALPERIOD")
                        {
                            var response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }, IsError = false };
                            return Request.CreateResponse(HttpStatusCode.OK, response);
                        }

                        var billId = Convert.ToInt32(inputmodel.ReturnPrimaryID);
                        var billdetails = _orgLicenseService.OrgLicenseBillDetail(billId, null);
                        if (billdetails != null)
                        {
                            _licenseNotificationViewModelService.OrgLicenseBillReadyNotify(billdetails);
                            var response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }, IsError = false };
                            return Request.CreateResponse(HttpStatusCode.OK, response);
                        }
                        else
                        {
                            LogWriter.WriteLogToFile("OrgTeamLicenseBillTobeRenewedJob_Error.txt", "Error Id" + data.ReturnTeamLicenseDetailId + " MsgText:" + "Null data in get data from ReturnPrimaryId:" + inputmodel.ReturnPrimaryID);
                        }
                    }
                    // For team license, if coach updates own/others team license number, then in such case it may not be required to generate bill.
                    // Bill gets auto generated by job in next billing date. So, to handle such case, following code has been added.
                    else if (inputmodel.ReturnPrimaryID == "BILLALREADYGENERATED" && inputmodel.TeamLicenseDetailId != null && inputmodel.TeamLicenseDetailId > 0)
                    {
                        var response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } }, IsError = false };
                        return Request.CreateResponse(HttpStatusCode.OK, response);
                    }
                    else
                    {
                        LogWriter.WriteLogToFile("OrgTeamLicenseBillTobeRenewedJob_Error.txt", "Error Id" + data.ReturnTeamLicenseDetailId + " MsgText:" + inputmodel.MsgText);
                    }
                }
            }
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }


        [HttpGet]
        [Route("GetAdditionalProducts")]
        public async Task<HttpResponseMessage> GetAdditionalProducts()
        {
            var outputModel = new CommonResponseModel();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            outputModel.Data = _organizationInfoService.GetPPNPackage(user.UserId);
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }


        [HttpDelete]
        [Route("deleteorgseason/{organizationId}/{seasonId}")]
        public async Task<IHttpActionResult> DeleteOrgseason(int organizationId, int seasonId)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var model = _orgSeasonService.Query(x => x.DeletedDate == null && x.OrganizationId == organizationId && x.SeasonId == seasonId).Select().FirstOrDefault();
            if (model == null)
            {
                ModelState.AddModelError("", "No Data found!");
                return BadRequest(ModelState);
            }
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                model.DeletedBy = _user.UserId;
                model.DeletedDate = DateTime.UtcNow;
                _orgSeasonService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(ModelState);
            }
        }
        #endregion

        #region Org Season Team

        [HttpPost]
        [Route("OrgPlayingCategorySave")]
        public async Task<IHttpActionResult> OrgPlayingCategorySave(PlayingCategoryModel model)
        {
            if (!ModelState.IsValid || model == null)
                return BadRequest(ModelState);
            if (model.MaxRosterSize < model.MinRosterSize)
            {
                ModelState.AddModelError("", "Max Roster size should be greater than Min Roster size");
                return BadRequest(ModelState);
            }
            if (model.AgeGroupId == null || model.AgeGroupId <= 0)
            {
                ModelState.AddModelError("", "Please Select Age Level");
                return BadRequest(ModelState);
            }

            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            model.RequestingUserId = _user.UserId;
            model.CreatedBy = _user.UserId;
            model.CreatedDate = DateTime.UtcNow;
            model.UpdatedBy = _user.UserId;
            model.UpdatedDate = DateTime.UtcNow;
            model.ActionType = model.PlayingCategoryId == 0 ? "ADD" : "UPDATE";
            _organizationInfoService.SavePlayingCategory(ref model);
            if (model.MsgType == "OK")
            {
                return Ok(model.ReturnPrimaryID);
            }
            ModelState.AddModelError("", model.MsgText);
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Route("OrgSeasonTeamCopy")]
        public async Task<HttpResponseMessage> OrgSeasonTeamCopy(OrgSeasonTeamCopyInputViewModel model)
        {
            if (!ModelState.IsValid || model == null)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgSeasonTeamCopyInputModel
            {
                CopyTeamMembers = model.CopyTeamMembers,
                UserId = _user.UserId,
                MsgText = "",
                MsgType = "",
                SeasonId = model.SeasonId,
                SeasonTeamXML = model.SeasonTeamXML,
                SeasonTeamList = ""

            };
            _organizationInfoService.OrgSeasonTeamCopy(ref input);

            if (input.MsgType != "ERROR")
            {
                var dataerror = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.OK, dataerror);
            }
            else
            {
                var dataerror = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);

                // return BadRequest(input.MsgText);
            }


        }

        [HttpGet]
        [Route("GetOrgSeasonTeams")]
        public async Task<HttpResponseMessage> GetOrgSeasonTeams([FromUri] OrgSeasonTeamsParamModel param)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            //int organizationId, Int16 year, int seasonId
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var model = new OrgSeasonTeamGetInput
            {
                RequestingUserId = user.UserId,
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"]
            };

            model.OrganizationId = param.OrganizationId ?? 0;
            model.SeasonId = param.SeasonId ?? 0;
            model.Field = param.Field;
            model.Direction = param.Direction;
            model.PageNumber = param.Page ?? 1;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 20;

            var returnMessageModel = new ReturnMessageModel();
            var data = _orgSeasonTeamService.GetOrgSeasonTeamModels(ref returnMessageModel, model);
            var outputModel = new CommonResponseModel();
            if (returnMessageModel.MsgType == "OK")
            {
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.Data = data;
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = returnMessageModel.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);

        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetOrgLeagueStandings")]
        public async Task<HttpResponseMessage> GetOrgLeagueStandings([FromUri] OrgLeagueStandingsModel param)
        {
            var outputModel = new CommonResponseModel();

            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }

            if (param.SeasonId == null || param.SeasonId <= 0)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please select season" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            //int organizationId, Int16 year, int seasonId
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var model = new OrgLeagueStandingsGetInput
            {
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"]
            };

            model.OrganizationId = param.OrganizationId ?? 0;
            model.SeasonId = param.SeasonId ?? 0;
            model.Field = param.Field;
            model.Direction = param.Direction;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 50;

            var returnMessageModel = new ReturnMessageModel();
            var data = _orgSeasonTeamService.GetOrgLeagueStandingsModels(ref returnMessageModel, model);
            if (returnMessageModel.MsgType == "OK")
            {
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            outputModel.Data = data;
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = returnMessageModel.MsgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);

        }

        [HttpGet]
        [AllowAnonymous]
        [Route("GetLeagueSeasonTeamsGameScores")]
        public async Task<HttpResponseMessage> GetLeagueSeasonTeamsGameScores([FromUri] LeagueSeasonTeamsGameScoresModel param)
        {
            var outputModel = new CommonResponseModel();

            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }

            if (param.SeasonId <= 0)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Please select season" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            var model = new LeagueSeasonTeamsGameScoresGetInput();

            model.SeasonId = param.SeasonId;
            model.SeasonTeamId = param.SeasonTeamId ?? 0;
            model.TimeZoneIdentifier = param.UserTimezone;
            model.Field = param.Field;
            //model.Direction = param.Direction;
            model.PageNumber = param.Page ?? 1;
            model.PageSize = param.PageSize ?? 50;


            var returnMessageModel = new ReturnMessageModel();
            var data = _orgSeasonTeamService.GetLeagueSeasonTeamGameScoresModel(model);

            outputModel.Data = data;
            outputModel.Message = new List<KeyValue>();
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        // Get uniform details of team members of a team using seasonteamid
        [HttpGet]
        [Route("GetOrgSeasonTeamUniform")]
        public async Task<HttpResponseMessage> GetOrgSeasonTeamUniform(int SeasonTeamId = 0)
        {
            var outputModel = new CommonResponseModel();

            if (SeasonTeamId <= 0)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "Error", Value = "Invalid Team Selected" } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }

            try
            {
                var data = _orgSeasonTeamService.GetOrgSeasonTeamUniform(SeasonTeamId);
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
        }

        [HttpGet]
        [Route("GetOrgActiveSeasonTeams/{orgId}/{seasonId?}/{showDistinctTeam?}")]
        public async Task<HttpResponseMessage> GetOrgActiveSeasonTeams(int orgId, int? seasonId = null, bool showDistinctTeam = false)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var outputModel = new CommonResponseModel();
            try
            {
                var data = _orgSeasonTeamService.GetOrgActiveSeasonTeams(user.UserId, orgId, seasonId, showDistinctTeam);
                outputModel.Data = data;
                outputModel.Message = new List<KeyValue>();
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }
            catch (Exception)
            {
                outputModel.IsError = true;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
        }

        [HttpDelete]
        [Route("deleteorgseasonteam/{seasonTeamId}")]
        public async Task<IHttpActionResult> DeleteOrgSeasonTeam(int seasonTeamId)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

                var seasonTeamInfo = _orgSeasonTeamService.GetSeasonTeamInfoById(seasonTeamId);
                var model = new OrgSeasonTeamUpdateInput();
                model.SeasonTeamId = seasonTeamId;
                model.DeletedBy = _user.UserId;
                model.DeletedDate = DateTime.UtcNow;
                model.ActionType = "DELETE";
                _orgSeasonTeamService.InsertUpdateOrgSeasonTeam(ref model);
                if (model.MsgType == "OK")
                {
                    _notificationViewModelService.SendSeasonTeamDeletedNotif(seasonTeamInfo, seasonTeamId, _user);
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        //Save from Team Roster Page
        [HttpPost]
        [Route("SaveOrganizationSeasonTeam")]
        public async Task<IHttpActionResult> SaveOrganizationSeasonTeam(OrgSeasonTeamModel model)
        {
            if (model == null || model.SeasonTeamId == 0)
            {
                ModelState.AddModelError("", "Invalid Request");
                return BadRequest(ModelState);
            }
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var orgSeasonTeam = new OrgSeasonTeamUpdateInput
                {
                    SeasonTeamId = model.SeasonTeamId,
                    ActionType = "UPDATE",
                    UpdatedBy = _user.UserId,
                    UpdatedDate = DateTime.UtcNow,
                    TeamColor = model.TeamColor,
                    League = model.League,
                    Gender = model.Gender
                };
                const string fileName = "roster.jpg";
                if (string.IsNullOrEmpty(model.RosterPhoto))
                {
                    orgSeasonTeam.RosterPhoto = string.Empty;
                }
                else if (model.SeasonTeamId != 0 && !string.IsNullOrEmpty(model.RosterPhoto) && model.RosterPhoto.Length > 1000)
                {
                    //save RosterPhoto to file and assign url in RosterPhoto
                    var rosterImage = UtilityHelpers.ConvertToImage(model.RosterPhoto);
                    var phyImageLocation = HttpContext.Current.Server.MapPath("~") + "//SeasonTeam//" + model.SeasonTeamId;
                    if (!Directory.Exists(phyImageLocation))
                    {
                        Directory.CreateDirectory(phyImageLocation);
                    }
                    rosterImage.Save(phyImageLocation + "//" + fileName);
                    model.RosterPhoto = "/SeasonTeam/" + model.SeasonTeamId + "/" + fileName;
                    orgSeasonTeam.RosterPhoto = model.RosterPhoto;
                }
                orgSeasonTeam.PlayingCategoryId = model.PlayingCategoryId;
                orgSeasonTeam.SeasonTeamName = model.SeasonTeamName;
                orgSeasonTeam.SponsorListXML = model.SponsorListXML;
                _orgSeasonTeamService.InsertUpdateOrgSeasonTeam(ref orgSeasonTeam);
                if (orgSeasonTeam.MsgType == "OK")
                {
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", orgSeasonTeam.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(orgSeasonTeam.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }

        }


        [HttpPost]
        [Route("OrgSeasonTeamSave")]
        public async Task<IHttpActionResult> OrgSeasonTeamSave(OrgSeasonTeamUpdateModel model)
        {
            try
            {
                if (model.PlayingCategoryId == 0)
                {
                    ModelState.AddModelError("", "Please Select Playing Category");
                    return BadRequest(ModelState);
                }
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                var data = new OrgSeasonTeamUpdateInput { SeasonTeamId = model.SeasonTeamId };
                if (model.SeasonTeamId == 0)
                {
                    data.ActionType = "ADD";
                    data.CreatedBy = _user.UserId;
                    data.CreatedDate = DateTime.UtcNow;
                }
                else
                {
                    data.ActionType = "UPDATE";
                    data.UpdatedBy = _user.UserId;
                    data.UpdatedDate = DateTime.UtcNow;
                }
                //  data.SeasonYear = model.SeasonYear;
                data.SeasonTeamName = model.SeasonTeamName;
                data.SeasonId = model.SeasonId;
                data.OrganizationId = model.OrganizationId;
                data.SportsId = model.SportsId;
                data.PlayingCategoryId = model.PlayingCategoryId;
                data.TeamTypeId = model.TeamTypeId;
                data.DivisionId = model.DivisionId;
                data.League = model.League;
                data.Gender = model.Gender;
                data.TeamColor = model.TeamColor;
                data.AllowCreateRoster = true;
                data.AllowToUseStat = model.AllowToUseStat;
                data.IsActive = model.IsActive;
                data.ReplicateNo = model.ReplicateNo;
                // data.CutoffMonth = model.CutoffMonth;
                // data.CutoffDay = model.CutoffDay;
                data.CutoffDate = model.CutoffDate;
                _orgSeasonTeamService.InsertUpdateOrgSeasonTeam(ref data);
                if (data.MsgType == "OK")
                {
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", data.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(data.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }

        }

        [HttpPost]
        [Route("addorgseasonteam")]
        public async Task<IHttpActionResult> AddOrgSeasonTeam(OrgSeasonTeamBulkAdd model)
        {
            if (!ModelState.IsValid || model == null) return BadRequest(ModelState);
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                model.CreatedBy = _user.UserId;
                model.CreatedDate = DateTime.UtcNow;
                model.IsActive = true;
                model.AllowCreateRoster = true;
                model.SeasonTeamName = model.SeasonTeamName;
                model.UserId = _user.UserId;
                _orgSeasonTeamService.InsertOrgSeasonTeamBulk(ref model);
                if (model.MsgType == "OK")
                {
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpGet]
        [Route("GetSeasonTeamDetails/{seasonTeamId}")]
        public async Task<IHttpActionResult> GetSeasonTeamDetails(int seasonTeamId)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetSeasonTeamDetailsById(seasonTeamId, _user.UserId, WebConfigurationManager.AppSettings["ApiURL"]);
            if (data.MessageModel.MsgType == "OK")
                return Ok(data);
            ModelState.AddModelError("", data.MessageModel.MsgText);
            return BadRequest(ModelState);
        }
        #endregion

        #region Roster
        [HttpPost]
        [Route("SaveSeasonTeamRoster")]
        public async Task<IHttpActionResult> SaveSeasonTeamRoster(SaveSeasonTeamRoster model)
        {
            if (!ModelState.IsValid)
            {
                ModelState.AddModelError("", "Invalid Model");
                return BadRequest(ModelState);
            }

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            _orgSeasonTeamService.InsertUpdateSeasonTeamRoster(user.UserId, user.UserId, DateTime.UtcNow,
                model.SeasonTeamId, model.RosterXml, ref msgType, ref msgText, model.RosterStatusType, model.LineUpCardXML, model.DefaultFormation);
            if (msgType == "OK")
            {
                if (model.RosterStatusType == "SUBMIT")
                {
                    if (model.Notify == true)
                    {
                        var seasonTeam = _orgSeasonTeamService.GetSeasonTeamInfoById(model.SeasonTeamId);
                        if (_organizationCoachService.IfUserIsAdmin(seasonTeam.OrganizationId, user.UserId))
                        {
                            //Notification to team coaches when team roster is approved.
                            var seasonTeamCoaches = _orgSeasonTeamService.GetSeasonTeamCoaches(model.SeasonTeamId, user.UserId);
                            _notificationViewModelService.SendCoachAssignedWhenTeamApprovedNotif(seasonTeamCoaches, user, seasonTeam.OrganizationName);

                            //Notification to team players when team roster is approved.
                            var teamMembers = _orgSeasonTeamService.GetTeamMember(model.SeasonTeamId, user.UserId);
                            var teamPlayers = teamMembers.Where(x => x.UserType == "P").ToList();
                            _notificationViewModelService.SendPlayerAssignedWhenTeamApprovedNotif(teamPlayers, user, seasonTeam.OrganizationName, seasonTeam.SeasonTeamName, seasonTeam.PlayingCategoryName);

                        }
                        else
                        {
                            //Notification to team admin when team roster is submitted by normal coach.
                            _notificationViewModelService.SendSubmitTeamRosterForApprovalNotif(seasonTeam, user);
                        }
                    }
                }
                return Ok(msgText);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }

        #endregion

        #region GetRosterApproval
        [HttpGet]
        [Route("GetRosterApproval/{organizationId}")]
        public async Task<IHttpActionResult> GetRosterApproval(int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetRosterApprovalList(organizationId: organizationId, requestingUserId: user.UserId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);
            //string msgType = string.Empty, msgText = string.Empty;
            //var model = new TeamRosterApprovalUpdateModel();
            //model.Notes = "xxxx";
            //model.RosterStatus = "A";
            //model.SeasonTeamId = 2190;

            //_orgSeasonTeamService.TeamRosterApprovalUpdate(model, user.UserId, ref msgType, ref msgText);
            //if (msgType == "OK")
            //{

            //}

            return Ok(data);
        }

        [HttpPost]
        [Route("TeamRosterApprovalUpdate")]
        public async Task<IHttpActionResult> TeamRosterApprovalUpdate(TeamRosterApprovalUpdateModel model)
        {
            if (model == null || ModelState.IsValid == false)
            {
                ModelState.AddModelError("", "Invalid Data");
                return BadRequest(ModelState);
            }
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            _orgSeasonTeamService.TeamRosterApprovalUpdate(model, user.UserId, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                if (model.Notify == true)
                {
                    var seasonTeamInfo = _orgSeasonTeamService.GetSeasonTeamInfoById(model.SeasonTeamId);
                    _notificationViewModelService.SendTeamRosterApprovalUpdateNotif(seasonTeamInfo, user, model.RosterStatus, model.Notes);

                    //Notification to team players when team roster is approved.
                    var teamMembers = _orgSeasonTeamService.GetTeamMember(model.SeasonTeamId, user.UserId);
                    var teamPlayers = teamMembers.Where(x => x.UserType == "P").ToList();
                    _notificationViewModelService.SendPlayerAssignedWhenTeamApprovedNotif(teamPlayers, user, seasonTeamInfo.OrganizationName, seasonTeamInfo.SeasonTeamName, seasonTeamInfo.PlayingCategoryName);

                    if (model.IsRosterApproved)
                    {
                        var seasonTeamCoaches = _orgSeasonTeamService.GetSeasonTeamCoaches(model.SeasonTeamId, user.UserId);
                        _notificationViewModelService.SendCoachAssignedWhenTeamApprovedNotif(seasonTeamCoaches, user, seasonTeamInfo.OrganizationName);
                    }
                }
                return Ok(msgType);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);

        }

        [HttpGet]
        [Route("GetRosterApprovalNotes/{seasonTeamId}")]
        public async Task<IHttpActionResult> GetRosterApprovalNotes(int seasonTeamId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetRosterApprovalNotesList(seasonTeamId: seasonTeamId, requestingUserId: user.UserId, timezone: "");
            return Ok(data);
        }

        #endregion

        #region Game Roster Approval by Sundar

        [HttpGet]
        [Route("GetGameRosterApprovalList/{organizationId}/{seasonId}")]

        public async Task<IHttpActionResult> GetGameRosterApprovalList(int organizationId, int seasonId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetGameRosterApprovalList(organizationId: organizationId, requestingUserId: user.UserId, seasonId: seasonId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);

            return Ok(data);
        }

        [HttpPost]
        [Route("GameRosterApprovalUpdate")]
        public async Task<IHttpActionResult> GameRosterApprovalUpdate(GameRosterApprovalUpdateModel model)
        {
            if (model == null || ModelState.IsValid == false)
            {
                ModelState.AddModelError("", "Invalid Data");
                return BadRequest(ModelState);
            }
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            _orgSeasonTeamService.GameRosterApprovalUpdate(model.GameRosterId, user.UserId, model.RosterStatus, model.Notes, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                if (model.IsRosterApproved && (model.Notify ?? false))
                {
                    var rosterTeam = _orgSeasonTeamService.GetGameRosterGeneralInfo(model.GameRosterId, user.UserId);
                    var eventInfo = _taskService.GetEventDetailById(model.GameRosterId, user.UserId, rosterTeam.OrganizationId, "", true);
                    // If admin, Game Roster is directly approved, otherwise roster is submitted to admin Coach
                    if (_organizationCoachService.IfUserIsAdmin(rosterTeam.OrganizationId, user.UserId))
                    {
                        // Notification to Game Roster Coach when game roster approved
                        var gameRosterCoaches = _orgSeasonTeamService.GetGameRosterCoaches(model.GameRosterId, user.UserId);
                        _notificationViewModelService.SendCoachAssignedWhenGameRosterApprovedNotif(gameRosterCoaches, user, eventInfo, rosterTeam.OrganizationName);

                        // Notification to Game Roster Player when game roster approved
                        var rosterPlayers = _orgSeasonTeamService.GetGameRosterPlayerUserIds(model.GameRosterId, user.UserId);
                        _notificationViewModelService.SendPlayerWhenGameRosterApprovedNotif(rosterPlayers, user, eventInfo, string.Empty, rosterTeam.SeasonTeamName);
                    }
                    else // Game Roster is submitted for approval
                    {
                        _notificationViewModelService.SendSubmitGameRosterForApprovalNotif(eventInfo, user);
                    }
                }
                return Ok(msgType);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);

        }

        #endregion Game Roster Approval

        #region CoachNotes
        [HttpGet]
        [Route("GetCoachNotes/{coachId}")]
        public async Task<IHttpActionResult> GetCoachNotes(int coachId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationInfoService.GetOrgCoachNotes(user.UserId, coachId, showAll: 1, timezone: "");
            return Ok(data);
        }
        #endregion

        #region OrgCoaches
        [HttpPost]
        [Route("OrganizationCoachUpdate")]
        public async Task<HttpResponseMessage> OrganizationCoachUpdate(OrganizationCoachUpdateModel model)
        {
            var outputModel = new CommonResponseModel { IsError = true };
            if (!ModelState.IsValid)
            {
                ModelState.AddModelError("", "Invalid Model");
                outputModel = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            var orgCoach = _organizationInfoService.GetOrgCoachInfoById(model.CoachId);
            var existingSpecialities = orgCoach.CoachSpeciality.Select(x => x.CoachSpecialityId).OrderBy(x => x).ToList();
            _organizationInfoService.OrganizationCoachUpdateByDetails(model, _user.UserId, _user.UserId, DateTime.UtcNow, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                if (orgCoach.CoachInfo != null && !string.IsNullOrEmpty(orgCoach.CoachInfo.FullName))
                    if (model.SpecialtyIdList.Except(existingSpecialities).ToList().Any() || model.SpecialtyIdList.Count() != existingSpecialities.Count())
                    {
                        // send coach speciality changed notification
                        _notificationViewModelService.SendCoachSpecialityChangedNotif(model.CoachId, _user, orgCoach.CoachInfo.FullName);
                    }
                outputModel.IsError = false;
                outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);

            }
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }
        //  OrganizationCoach for roster
        [HttpGet]
        [Route("GetOrgCoaches/{organizationId}/{seasonteamid}/{sportsid}/{filterseasonteam}/{showall}")]
        public async Task<IHttpActionResult> GetOrgCoaches(int organizationId, int seasonTeamId = 0, int sportsId = 0, int filterSeasonTeam = 0, int showall = 1)
        {
            var rootURL = WebConfigurationManager.AppSettings["ApiURL"];
            var data = _organizationInfoService.GetOrgCoachInfo(organizationId: organizationId, seasonTeamId: seasonTeamId, filterseasonteam: filterSeasonTeam, sportsId: sportsId, showAll: showall, rootURL: rootURL);
            return Ok(data);
        }

        //[HttpGet]
        //[Route("GetCoachDetailsWithSpecialities/{coachId}")]
        //public async Task<IHttpActionResult> GetCoachDetailsWithSpecialities(int coachId)
        //{
        //    var data = _organizationInfoService.GetOrgCoachInfoById(coachId: coachId);
        //    return Ok(data);
        //}
        [HttpGet]
        [Route("GetOrganizationCoaches")]
        public OrgCoachDetails_Pagination GetOrganizationCoaches([FromUri] OrgCoachesParamModel param)
        {
            const int coachId = 0;

            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationInfoService.GetOrganizationCoaches(_user.UserId, coachId: coachId, organizationId: param.Id ?? 0, showTerminatedCoaches: param.ShowTerminatedCoaches, showImage: true, pageNumber: param.Page ?? 1, pageSize: param.PageSize ?? 10, showAll: 0, sortField: param.Field, sortOrder: param.Direction, rootURL: WebConfigurationManager.AppSettings["ApiURL"], searchTxt: param.SearchText ?? string.Empty);
            return data;
        }

        [HttpGet]
        [Route("GetAdminCoachWhoHaveCC")]
        public List<OrgAdminCoachDetailsWithCC> GetAdminCoachWhoHaveCC([FromUri] int orgId)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationInfoService.GetAdminCoachWhoHaveCC(_user.UserId, orgId);
            return data;
        }

        // Get Organizations List which have League Management Package
        [HttpGet]
        [AllowAnonymous]
        [Route("GetOrganizationsWithLeagueManagement")]
        public List<OrgWithLeagueManagementModel> GetOrganizationsWithLeagueManagement()
        {
            var data = _organizationInfoService.GetOrganizationsWithLeagueManagement();
            return data;
        }


        [HttpGet]
        [Route("GetCoachOrganizationTeams")]
        public async Task<IHttpActionResult> GetCoachOrganizationTeams([FromUri] CoachOrgTeamsParamModel param)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationInfoService.GetCoachAssignedTeamById(_user.UserId, param.CoachId ?? 0, param.Page ?? 1, param.PageSize ?? 10, 0, param.Field, param.Direction, WebConfigurationManager.AppSettings["ApiURL"]);
            return Ok(data);
        }

        [HttpDelete]
        [Route("DeleteSeasonTeamCoach/{TeamCoachId}")]
        public async Task<IHttpActionResult> DeleteSeasonTeamCoach(int TeamCoachId)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

                var seasonCoachInfo = _organizationInfoService.GetAssignedTeamCoach(TeamCoachId);

                SeasonTeamCoachUpdateInput model = new SeasonTeamCoachUpdateInput();
                model.TeamCoachId = TeamCoachId;
                model.DeletedBy = _user.UserId;
                model.DeletedDate = DateTime.UtcNow;
                model.ActionType = "DELETE";
                _orgSeasonTeamService.InsertUpdateDeleteSeasonCoach(ref model);
                if (model.MsgType == "OK")
                {
                    // send notification to other coaches that coach has been deleted from the team
                    if (seasonCoachInfo != null)
                    {
                        //var orgInfo = _organizationCoachService.GetOrgInfoOfCoach(seasonCoachInfo.CoachId);
                        //var actualReceivers = _notificationViewModelService.SendCoachDeletedNotif(seasonCoachInfo, _user);
                        //this.SendEmailForCoachDeleted(seasonCoachInfo, _user, actualReceivers, orgInfo.OrganizationId, orgInfo.OrganizationName);
                    }

                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpPost]
        [Route("saveseasonteamcoach")]
        public async Task<IHttpActionResult> SaveSeasonTeamCoach(SeasonTeamCoachUpdateInput model)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                model.UserId = _user.UserId;
                if (model.TeamCoachId == 0)
                {
                    model.ActionType = "ADD";
                    model.CreatedBy = _user.UserId;
                    model.CreatedDate = DateTime.UtcNow;
                }
                else
                {
                    model.ActionType = "UPDATE";
                    model.UpdatedBy = _user.UserId;
                    model.UpdatedDate = DateTime.UtcNow;
                }

                model.SeasonTeamId = model.SeasonTeamId;
                model.AvailableId = 1;
                model.IsActive = true;
                _orgSeasonTeamService.InsertUpdateDeleteSeasonCoach(ref model);
                if (model.MsgType == "OK")
                {
                    //// send notification to other coaches that coach has been assigned to the team
                    //var seasonCoachInfo = _organizationInfoService.GetAssignedTeamCoach(model.CoachId, model.CoachTitle, model.SeasonTeamId);

                    //var actualReceivers = _notificationViewModelService.SendCoachAssignedNotif(seasonCoachInfo, _user, model.CoachId);
                    //var orgInfo = _organizationCoachService.GetOrgInfoOfCoach(model.CoachId);

                    //this.SendEmailForCoachAssigned(seasonCoachInfo, _user, actualReceivers, orgInfo.OrganizationId, orgInfo.OrganizationName);
                    return Ok(model);
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }

        }





        [HttpPost]
        [Route("UpdateOrgCoachOwner")]
        public async Task<HttpResponseMessage> UpdateOrgCoachOwner(OrgOwnerModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            string msgType = string.Empty, msgText = string.Empty;
            try
            {
                var results = _organizationViewModelService.UpdateOrgOwner(model.OrganizationId, model.AssignedOwnerUserId, ref msgType, ref msgText);
                if (msgType == "OK")
                {
                    var outputModel = new CommonResponseModel();
                    outputModel.Data = model;
                    outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                    return Request.CreateResponse(HttpStatusCode.OK, results);
                }
                var errorModel = new CommonResponseModel();
                errorModel.Data = results;
                errorModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, results);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, exceptionResult);
            }
        }
        #endregion

        #region Mail Notification
        private void SendEmailForCoachAssigned(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user, List<IdEmailArrayModel> actualReceivers, int coachOrgId, string coachOrgName)
        {
            var eventCoachAssignedTemplate = _messageTemplateService.GetMessageTemplateByName("CoachAssignedToTeamNotifyMail");
            if (eventCoachAssignedTemplate != null)
            {
                var emailAccount = eventCoachAssignedTemplate.EmailAccount;
                if (emailAccount != null)
                {
                    var currentUserFullName = user.FirstName + " " + user.LastName;
                    // replace placeholders in email template
                    var emailSubject = eventCoachAssignedTemplate.Subject;
                    emailSubject = emailSubject.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);

                    var sbMessage = new StringBuilder();
                    sbMessage.Append(eventCoachAssignedTemplate.Body);
                    sbMessage.Replace("%COACHNAME%", seasonCoachInfo.FullName);
                    sbMessage.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);
                    sbMessage.Replace("%TEAMSKILLLEVEL%", "( " + seasonCoachInfo.PlayingCategoryName + " )");
                    sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                    // Push to Queued Email
                    foreach (var receiver in actualReceivers)
                    {
                        var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(receiver.Email, coachOrgId);
                        if (!isUnsubscribed)
                        {
                            var queuedEmail = new QueuedEmail
                            {
                                To = receiver.Email,
                                Subject = emailSubject,
                                Priority = 20,
                                SentTries = 0,
                                CreatedOnUtc = DateTime.UtcNow,
                                FromName = string.IsNullOrEmpty(coachOrgName) ? emailAccount.DisplayName : coachOrgName,
                                From = emailAccount.Email,
                                EmailAccountId = emailAccount.Id,
                                Body = sbMessage.ToString()
                            };
                            _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId, coachOrgId);
                        }
                    }
                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }

        private void SendEmailForCoachDeleted(AssignedTeamCoachGeneralInfo seasonCoachInfo, UserInfo user, List<IdEmailArrayModel> actualReceivers, int coachOrgId, string coachOrgName)
        {
            var eventCoachAssignedTemplate = _messageTemplateService.GetMessageTemplateByName("CoachDeletedFromTeamNotifyMail");
            if (eventCoachAssignedTemplate != null)
            {
                var emailAccount = eventCoachAssignedTemplate.EmailAccount;
                if (emailAccount != null)
                {
                    var currentUserFullName = user.FirstName + " " + user.LastName;
                    // replace placeholders in email template
                    var emailSubject = eventCoachAssignedTemplate.Subject;
                    emailSubject = emailSubject.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);

                    var sbMessage = new StringBuilder();
                    sbMessage.Append(eventCoachAssignedTemplate.Body);
                    sbMessage.Replace("%COACHNAME%", seasonCoachInfo.FullName);
                    sbMessage.Replace("%TEAMNAME%", seasonCoachInfo.SeasonTeamName);
                    sbMessage.Replace("%TEAMSKILLLEVEL%", "( " + seasonCoachInfo.PlayingCategoryName + " )");
                    sbMessage.Replace("%WEBURL%", UtilityHelpers.GetAppSettings("WebURL"));

                    // Push to Queued Email
                    foreach (var receiver in actualReceivers)
                    {
                        var isUnsubscribed = _emailUnsubscribedService.CheckIfEmailIsUnsubscribed(receiver.Email, coachOrgId);
                        if (!isUnsubscribed)
                        {
                            var queuedEmail = new QueuedEmail
                            {
                                To = receiver.Email,
                                Subject = emailSubject,
                                Priority = 20,
                                SentTries = 0,
                                CreatedOnUtc = DateTime.UtcNow,
                                FromName = string.IsNullOrEmpty(coachOrgName) ? emailAccount.DisplayName : coachOrgName,
                                From = emailAccount.Email,
                                EmailAccountId = emailAccount.Id,
                                Body = sbMessage.ToString()
                            };
                            _queuedEmailService.InsertQueuedEmail(queuedEmail, user.UserId, coachOrgId);
                        }
                    }
                    _unitOfWorkAsync.SaveChanges();
                }
            }
        }
        #endregion

        #region Ticker
        [HttpPost]
        [Authorize]
        [Route("UpdateTicker")]
        public IHttpActionResult UpdateTicker(EventTickerUpdateModel model)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                if (model.EventTickerId == 0)
                {
                    model.ActionType = "ADD";
                    model.CreatedBy = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                    model.CreatedDate = DateTime.UtcNow;
                }
                else
                {
                    model.ActionType = "UPDATE";
                    model.UpdatedBy = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
                    model.UpdatedDate = DateTime.UtcNow;
                }

                _eventTickerService.SaveTicker(model);
                return Ok();
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }

        }

        [HttpDelete]
        [Authorize]
        [Route("DelTicker/{id}")]
        public IHttpActionResult DelTicker(int id)
        {
            if (id == 0) return Ok();
            var deletingData = new EventTickerUpdateModel { EventTickerId = id, ActionType = "DELETE" };
            var currentDate = DateTime.UtcNow;
            deletingData.ValidUpto = currentDate;
            deletingData.StartDate = currentDate;
            deletingData.DeletedBy = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name).UserId;
            deletingData.DeletedDate = currentDate;

            _eventTickerService.SaveTicker(deletingData);

            return Ok();
        }

        [HttpGet]
        [Authorize]
        [Route("GetTicker/{userTimeZone}/{orgId}")]
        public IEnumerable<EventTicker> GetTicker(string userTimeZone, int orgId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            return _eventTickerService.GetTicker(user.UserId, null, userTimeZone, orgId, 1, 10, 0);
        }

        [HttpGet]
        [Authorize]
        [Route("ShowValidTicker/{userTimeZone}/{orgId}")]
        public IEnumerable<ShowTicker> ShowValidTicker(string userTimeZone, int orgId = 0)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            return _eventTickerService.GetValidTicker(user.UserId, userTimeZone, 1, 10, 1, orgId);
        }
        #endregion

        #region PlayerTracker

        //sp.EligibilityCriteria.select

        [HttpGet]
        [Route("GetOrgEligibilityCriteria/{organizationId}")]
        public async Task<HttpResponseMessage> EligibilityCriteria(int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetOrgEligibleCriteria(user.UserId, organizationId);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }




        [HttpGet]
        [Route("GetCurrentSeasonTeam/{organizationId}")]
        public async Task<HttpResponseMessage> GetCurrentSeasonTeam(int organizationId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetCurrentSeasonTeams(user.UserId, organizationId, WebConfigurationManager.AppSettings["ApiURL"]);
            var outputModel = new CommonResponseModel();
            outputModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }

        [HttpGet]
        [Route("GetPlayerTracker")]
        public async Task<HttpResponseMessage> GetPlayerTracker([FromUri] PlayerTrackerParamModel param)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var model = new PlayerTrackerInputModel
            {
                Dir = param.Dir,
                Field = param.Field,
                OrgId = param.OrganizationId ?? 0,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                PlayerName = param.PlayerName,
                RequestingUserId = user.UserId,
                RootURL = WebConfigurationManager.AppSettings["ApiURL"],
                SeasonId = param.SeasonId ?? 0,
                SeasonTeamId = param.SeasonTeamId ?? 0,
                ShowAll = 0,
                IsOrgMemberOnly = param.IsOrgMemberOnly ?? false,
                ShowDeleted = 0
            };

            var data = _orgSeasonTeamService.PlayerTrackerGet(model);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("SavePlayerTracker")]
        public async Task<HttpResponseMessage> SavePlayerTracker(PlayerTrackerUpdateModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;
            _orgSeasonTeamService.SavePlayerTracker(model, user.UserId, ref msgType, ref msgText);
            var outputModel = new CommonResponseModel();
            if (msgType == "OK")
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            outputModel.IsError = true;
            outputModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } };
            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);

        }
        [HttpGet]
        [Route("GetPlayerTrackerEligibility")]
        public async Task<IHttpActionResult> GetPlayerTrackerEligibility([FromUri] PlayerTrackerEligibilityParamModel param)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var model = new PlayerTrackerEligibilityInputModel
            {
                Direction = param.Dir,
                Field = param.Field,
                OrganizationId = param.OrganizationId ?? 0,
                PageNumber = param.Page ?? 1,
                PageSize = param.PageSize ?? 10,
                PlayerName = param.PlayerName,
                RootURL = WebConfigurationManager.AppSettings["ApiURL"],
                SeasonId = param.SeasonId ?? 0,
                SeasonTeamId = param.SeasonTeamId ?? 0,
                ShowAll = 0,
                UserId = user.UserId
            };

            var data = _orgSeasonTeamService.GetPlayerTrackerEligibilitBySeasonTeam(model);
            return Ok(data);
        }
        [HttpGet]
        [Route("GetPlayerTrackerLookUp/{seasonId}/{playerId}")]
        public async Task<IHttpActionResult> GetPlayerTrackerLookUp(int seasonId, int playerId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var lookupJson = string.Empty;
            _orgSeasonTeamService.GetPlayerTrackerLookUpJson(user.UserId, ref lookupJson, seasonId, playerId);
            var lookupJsonObj = JsonConvert.DeserializeObject(lookupJson);
            return Ok(lookupJsonObj);
        }


        #endregion

        #region Organization Sponsor Setting
        [HttpPost]
        [Route("OrgSponsorUpdate")]
        public IHttpActionResult OrgSponsorUpdate(OrgSponsorModel model)
        {
            if (model == null || ModelState.IsValid == false)
            {
                ModelState.AddModelError("", "Invalid Model");
                return BadRequest(ModelState);
            }
            var data = new OrgSponsorUpdateInput();
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            data.Address = model.SponsorAddress;
            data.ContactPerson = model.ContactPerson;
            data.Email = model.Email;
            data.FundAmount = Convert.ToDecimal(model.Amount);
            data.PhoneNumber = model.PhoneNumber;
            data.SponsorName = model.SponsorName;
            data.OrganizationId = model.OrganizationId;
            data.OrgSponsorId = model.SponsorId;
            data.SeasonTeamId = model.SeasonTeamId;
            data.IsActive = true;
            if (model.SponsorId == 0)
            {
                data.ActionType = "ADD";
                data.CreatedBy = user.UserId;
                data.CreatedDate = DateTime.UtcNow;
            }
            else
            {
                data.ActionType = "UPDATE";
                data.UpdatedBy = user.UserId;
                data.UpdatedDate = DateTime.UtcNow;
            }
            _organizationInfoService.OrganizationSponsorUpdate(ref data);
            if (data.MsgType == "OK")
            {
                var dataid = Convert.ToInt32(data.ReturnPrimaryID);
                if (data.ActionType == "ADD")
                {
                    // send notification to coaches about added sponsor
                    _notificationViewModelService.SendSponsorAddedNotif(data.SponsorName, user, data.OrganizationId);
                }
                return Ok(dataid);
            }
            return BadRequest(data.MsgText);
        }
        #endregion

        #region OrgPlayer Doc

        [HttpGet]
        [Route("GetOrgPlayerDocs/{playerId}/{orgId?}")]
        public IHttpActionResult GetOrgPlayerDocs(int playerId, int? orgId = 0)
        {
            _user = Startup.UserManagerFactory().FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var uri = WebConfigurationManager.AppSettings["ApiURL"];//HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
            var query = _docSharedWithService.GetOrgPlayerDoc(uri, _user.UserId, playerId, out msgType, out msgText, orgId);
            if (msgType != "OK")
            {
                ModelState.AddModelError("", msgText);
                return BadRequest(ModelState);
            }
            var orgPlayerDocModels = query as OrgPlayerDocModel[] ?? query.ToArray();
            foreach (var item in orgPlayerDocModels)
            {
                var removeLink = true;
                var extension = Path.GetExtension(item.DocumentPath);
                string imagefile;
                switch (extension)
                {
                    case ".doc":
                    case ".docx":
                    case ".ppt":
                    case ".pptx":
                    case ".xls":
                    case ".xlsx":
                        imagefile = "doc.png";
                        break;
                    case ".pdf":
                        imagefile = "pdf.png";
                        break;
                    case ".jpg":
                    case ".jpeg":
                    case ".png":
                        imagefile = "img.png";
                        removeLink = false;
                        break;
                    default:
                        imagefile = "doc.png";
                        break;
                }
                item.ThumbImagePath = uri + "/Content/images/" + imagefile;
                if (removeLink)
                {
                    item.DocumentPath = null;
                }
            }
            return Ok(orgPlayerDocModels.ToList());
        }


        [HttpGet]
        [Route("GetOrgPlayerDocsByUserIdAndOrgId/{userId}/{orgId}")]
        public IHttpActionResult GetOrgPlayerDocsByUserIdAndOrgId(int userId, int orgId)
        {
            _user = Startup.UserManagerFactory().FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var uri = WebConfigurationManager.AppSettings["ApiURL"];//HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
            var query = _docSharedWithService.GetOrgPlayerDoc(uri, _user.UserId, 0, out msgType, out msgText, orgId, userId);
            if (msgType != "OK")
            {
                ModelState.AddModelError("", msgText);
                return BadRequest(ModelState);
            }
            var orgPlayerDocModels = query as OrgPlayerDocModel[] ?? query.ToArray();
            foreach (var item in orgPlayerDocModels)
            {
                var removeLink = true;
                var extension = Path.GetExtension(item.DocumentPath);
                string imagefile;
                switch (extension)
                {
                    case ".doc":
                    case ".docx":
                    case ".ppt":
                    case ".pptx":
                    case ".xls":
                    case ".xlsx":
                        imagefile = "doc.png";
                        break;
                    case ".pdf":
                        imagefile = "pdf.png";
                        break;
                    case ".jpg":
                    case ".jpeg":
                    case ".png":
                        imagefile = "img.png";
                        removeLink = false;
                        break;
                    default:
                        imagefile = "doc.png";
                        break;
                }
                item.ThumbImagePath = uri + "/Content/images/" + imagefile;
                if (removeLink)
                {
                    item.DocumentPath = null;
                }
            }
            return Ok(orgPlayerDocModels.ToList());
        }



        [HttpGet]
        [Route("GetOrgPlayerDocsByUserIdAndOrgIdV2")]
        public IHttpActionResult GetOrgPlayerDocsByUserIdAndOrgIdV2([FromUri] OrgPlayerDocsViewModel model)
        {
            _user = Startup.UserManagerFactory().FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var uri = WebConfigurationManager.AppSettings["ApiURL"];//HttpContext.Current.Request.Url.Scheme + "://" + HttpContext.Current.Request.Url.Authority + HttpContext.Current.Request.ApplicationPath;
                                                                    // var query = _docSharedWithService.GetOrgPlayerDoc(uri, _user.UserId, 0, out msgType, out msgText, orgId, userId);
            model.Url = uri;
            var data = _organizationViewModelService.GetPlayerDocAndOrgPlayerDocViewModelkSrvV2(model);

            //var orgPlayerDocModels = query as OrgPlayerDocModel[] ?? query.ToArray();
            var orgPlayerDocModels = (List<OrgPlayerDocModel>)data.Data;

            foreach (var item in orgPlayerDocModels)
            {
                var removeLink = true;
                var extension = Path.GetExtension(item.DocumentPath);
                string imagefile;
                switch (extension)
                {
                    case ".doc":
                    case ".docx":
                    case ".ppt":
                    case ".pptx":
                    case ".xls":
                    case ".xlsx":
                        imagefile = "doc.png";
                        break;
                    case ".pdf":
                        imagefile = "pdf.png";
                        break;
                    case ".jpg":
                    case ".jpeg":
                    case ".png":
                        imagefile = "img.png";
                        removeLink = false;
                        break;
                    default:
                        imagefile = "doc.png";
                        break;
                }
                item.ThumbImagePath = uri + "/Content/images/" + imagefile;
                if (removeLink)
                {
                    item.DocumentPath = null;
                }
            }

            var returnModel = new CommonResponseModel();
            data.Data = orgPlayerDocModels.ToList();

            return Ok(data);
            //return Ok(orgPlayerDocModels.ToList());
        }



        [HttpGet]
        [Route("DownloadPlayerDoc/{id}")]
        public async Task<HttpResponseMessage> DownloadPlayerDoc(int id)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgType = "", msgText = "";
            var orgPlayerDoc = _docSharedWithService.GetPlayerSharedDocDownloadLink(user.UserId, id, out msgType, out msgText);
            if (msgType != "OK") return Request.CreateResponse(HttpStatusCode.NotFound, msgText);

            var path = HttpContext.Current.Server.MapPath("~/" + orgPlayerDoc.DocumentPath);
            var result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
            {
                FileName = Path.GetFileName(orgPlayerDoc.PhysicalDocumentName)
            };
            result.Content.Headers.ContentType =
                new MediaTypeHeaderValue("application/octet-stream");
            return result;
        }

        #endregion

        #region Game Roster

        [HttpGet]
        [Route("GetGameRosterDetails/{eventMetaId}")]
        public async Task<IHttpActionResult> GetGameRosterDetails(int eventMetaId)
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetGameRosterDetails(eventMetaId, _user.UserId, "ALL", WebConfigurationManager.AppSettings["ApiURL"]);
            if (data.MessageModel.MsgType == "OK")
                return Ok(data);
            ModelState.AddModelError("", data.MessageModel.MsgText);
            return BadRequest(ModelState);
        }

        [HttpGet]
        [Route("GetGameRosterLineUpCard/{eventMetaId}/{isOfOpponentTeam?}")]
        public async Task<IHttpActionResult> GetGameRosterLineUpCard(int eventMetaId, bool isOfOpponentTeam = false)    // Here isOfOpponentTeam must be True only if we are trying to get lineup of Opponent Team only. For Home team, it must be false.
        {
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _orgSeasonTeamService.GetGameRosterLineUpCard(eventMetaId, _user.UserId, WebConfigurationManager.AppSettings["ApiURL"], isOfOpponentTeam);
            var model = new CommonResponseModel { Message = new List<KeyValue>(), IsError = false, Data = data };
            return Ok(model);
        }

        [HttpPost]
        [Route("SaveGameRoster")]
        public async Task<IHttpActionResult> SaveGameRoster(GameRosterSaveModel model)
        {
            if (!ModelState.IsValid)
            {
                ModelState.AddModelError("", "Invalid Model");
                return BadRequest(ModelState);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            string msgType = string.Empty, msgText = string.Empty;

            GameRosterUpdateInputModel gameRosterModel = new GameRosterUpdateInputModel();
            gameRosterModel.GameRosterId = model.GameRosterId;
            gameRosterModel.SeasonTeamId = model.SeasonTeamId;
            gameRosterModel.RosterXml = model.RosterXml;
            gameRosterModel.LineUpCardXML = model.LineUpCardXML;
            gameRosterModel.RosterStatusType = model.RosterStatusType;
            gameRosterModel.GameRosterName = model.GameRosterName;
            gameRosterModel.UserId = _user.UserId;
            gameRosterModel.MsgText = string.Empty;
            gameRosterModel.MsgType = string.Empty;
            gameRosterModel.RosterFormation = model.RosterFormation;

            _orgSeasonTeamService.GameRosterUpdate(gameRosterModel, ref msgType, ref msgText);
            if (msgType == "OK")
            {
                if (model.RosterStatusType == "SUBMIT")
                {
                    if (model.Notify == true)
                    {
                        var seasonTeam = _orgSeasonTeamService.GetSeasonTeamInfoById(model.SeasonTeamId);
                        var eventInfo = _taskService.GetEventDetailById(model.GameRosterId, _user.UserId, seasonTeam.OrganizationId, "", true);

                        if (_organizationCoachService.IfUserIsAdmin(seasonTeam.OrganizationId, _user.UserId))
                        {
                            var rosterCoachesParam = new CoachListFilterModel
                            {
                                GameRosterId = model.GameRosterId,
                                OrganizationId = seasonTeam.OrganizationId,
                                RequestingUserId = _user.UserId,
                                RootURL = string.Empty
                            };

                            // Notification to Game Roster Coaches when game roster approved
                            var gameRosterCoaches = _orgSeasonTeamService.GetGameRosterCoaches(model.GameRosterId, _user.UserId);
                            _notificationViewModelService.SendCoachAssignedWhenGameRosterApprovedNotif(gameRosterCoaches, _user, eventInfo, seasonTeam.OrganizationName);

                            // Notification to Game Roster Players when game roster approved
                            var rosterPlayers = _orgSeasonTeamService.GetGameRosterPlayerUserIds(model.GameRosterId, _user.UserId);
                            _notificationViewModelService.SendPlayerWhenGameRosterApprovedNotif(rosterPlayers, _user, eventInfo, string.Empty, seasonTeam.SeasonTeamName);
                        }
                        else
                        {
                            _notificationViewModelService.SendSubmitGameRosterForApprovalNotif(eventInfo, _user);
                        }
                    }
                }
                return Ok(msgText);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Route("savegamerostercoach")]
        public async Task<IHttpActionResult> SaveGameRosterCoach(GameRosterCoachInputUpdateModel model)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                model.UserId = _user.UserId;
                if (model.GameRosterCoachId == 0)
                {
                    model.ActionType = "ADD";
                    model.CreatedBy = _user.UserId;
                    model.CreatedDate = DateTime.UtcNow;
                }
                else
                {
                    model.ActionType = "UPDATE";
                    model.UpdatedBy = _user.UserId;
                    model.UpdatedDate = DateTime.UtcNow;
                }

                _orgSeasonTeamService.GameRosterCoachUpdate(ref model);
                if (model.MsgType == "OK")
                {
                    // send notification to other coaches that coach has been assigned to the team
                    //var seasonCoachInfo = _organizationInfoService.GetAssignedTeamCoach(model.CoachId, model.CoachTitle, model.SeasonTeamId);
                    //var actualReceivers = _notificationViewModelService.SendCoachAssignedNotif(seasonCoachInfo, _user, model.CoachId);
                    //this.SendEmailForCoachAssigned(seasonCoachInfo, _user, actualReceivers);
                    return Ok(model);
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);

            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                return BadRequest(modelStateDictionary);
            }

        }

        [HttpDelete]
        [Route("DeleteGameRosterCoach/{gameRosterCoachId}")]
        public async Task<IHttpActionResult> DeleteGameRosterCoach(int gameRosterCoachId)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                GameRosterCoachInputUpdateModel model = new GameRosterCoachInputUpdateModel();
                model.GameRosterCoachId = gameRosterCoachId;
                model.DeletedBy = _user.UserId;
                model.DeletedDate = DateTime.UtcNow;
                model.ActionType = "DELETE";
                _orgSeasonTeamService.GameRosterCoachUpdate(ref model);
                if (model.MsgType == "OK")
                {
                    // send notification to other coaches that coach has been deleted from the team
                    //var actualReceivers = _notificationViewModelService.SendCoachDeletedNotif(seasonCoachInfo, _user);
                    //this.SendEmailForCoachDeleted(seasonCoachInfo, _user, actualReceivers);
                    return Ok();
                }
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", model.MsgText);
                ErrorSignal.FromCurrentContext().Raise(new Exception(model.MsgText));
                return BadRequest(modelStateDictionary);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        [HttpGet]
        [Route("GetGameRosterCoachList/{orgId}/{gameRosterId}")]
        public async Task<IHttpActionResult> GetGameRosterCoachList(int orgId, int gameRosterId)
        {
            try
            {
                _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                CoachListFilterModel model = new CoachListFilterModel();
                model.RootURL = WebConfigurationManager.AppSettings["ApiURL"];
                model.RequestingUserId = _user.UserId;
                model.FilterGameRoster = 1;
                model.OrganizationId = orgId;
                model.GameRosterId = gameRosterId;
                var data = _orgSeasonTeamService.GetOrgCoachesForGameRoster(model);
                return Ok(data);
            }
            catch (Exception ex)
            {
                var modelStateDictionary = new ModelStateDictionary();
                modelStateDictionary.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(modelStateDictionary);
            }
        }

        #endregion

        #region RecruitingCoach
        [HttpPost]
        [Authorize]
        [Route("SaveRecruitingCoach")]
        public async Task<HttpResponseMessage> SaveRecruitingCoach(RecruitingCoachModel model)
        {
            if (model.SportsId <= 0)
                model.SportsId = null;
            if (model.DesignationId <= 0)
                model.DesignationId = null;
            var resultsdata = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                resultsdata = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
            }
            _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (model.RecruitingCoachId == 0)
            {
                var data = new RecruitingCoach
                {
                    CoachName = model.CoachName,
                    Address = model.Address,
                    OrganizationId = model.OrganizationId,
                    PhoneNo = model.PhoneNo,
                    Email = model.Email,
                    Institute = model.Institute,
                    CoachTitleId = (model.DesignationId <= 0) ? null : model.DesignationId,
                    Notes = model.Notes,
                    SportsId = model.SportsId,
                    CreatedBy = _user.UserId,
                    CreatedDate = DateTime.UtcNow
                };

                _recruitingCoachService.Insert(data);
            }
            else
            {
                var data = _recruitingCoachService.Query(x => x.RecruitingCoachId == model.RecruitingCoachId).Select().FirstOrDefault();
                if (data != null)
                {
                    data.CoachName = model.CoachName;
                    data.CoachTitleId = (model.DesignationId <= 0) ? null : model.DesignationId;
                    data.Address = model.Address;
                    data.PhoneNo = model.PhoneNo;
                    data.Email = model.Email;
                    data.Institute = model.Institute;
                    data.Notes = model.Notes;
                    data.SportsId = model.SportsId;
                    _recruitingCoachService.Update(data);
                }
            }
            _unitOfWorkAsync.SaveChanges();
            return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
        }

        [HttpGet]
        [Authorize]
        [Route("GetRecruitingCoach/{organizationId}")]
        public async Task<HttpResponseMessage> GetRecruitingCoach(int organizationId)
        {
            var data = _recruitingCoachService.Query(x => x.OrganizationId == organizationId)
                                              .Include(x => x.CoachTitle)
                                              .Include(x => x.SportsType).Select().ToList();
            var RecruitingCoachList = new List<RecruitingCoachModel>();
            foreach (var obj in data)
            {
                RecruitingCoachModel recruitingCoachModel = new RecruitingCoachModel
                {
                    RecruitingCoachId = obj.RecruitingCoachId,
                    OrganizationId = obj.OrganizationId,
                    CoachName = obj.CoachName,
                    Address = obj.Address,
                    PhoneNo = obj.PhoneNo,
                    Email = obj.Email,
                    Institute = obj.Institute,
                    DesignationId = obj.CoachTitleId,
                    Notes = obj.Notes,
                    DesignationName = (obj.CoachTitle != null) ? obj.CoachTitle.CoachTitle : "",
                    SportsId = obj.SportsId,
                    SportsName = (obj.SportsType != null) ? obj.SportsType.SportsName : ""
                };
                RecruitingCoachList.Add(recruitingCoachModel);
            }
            var resultsdata = new CommonResponseModel();
            resultsdata.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            resultsdata.Data = RecruitingCoachList;
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Authorize]
        [Route("GetRecruitingCoachList")]
        // This is working old API for getting Recruiting coach using EF.
        public async Task<HttpResponseMessage> GetRecruitingCoachList([FromUri]CommonOrgPagingInputModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            model.RequestingUserId = user.UserId;
            if (model.SearchText == null)
            {
                model.SearchText = "";
            }

            var data = _recruitingCoachService.Query(x => x.OrganizationId == model.OrganizationId)
                                              .Include(x => x.CoachTitle)
                                              .Include(x => x.SportsType)
                                              .Select(x => new RecruitingCoachModel
                                              {
                                                  RecruitingCoachId = x.RecruitingCoachId,
                                                  OrganizationId = x.OrganizationId,
                                                  CoachName = x.CoachName,
                                                  Address = x.Address,
                                                  PhoneNo = x.PhoneNo,
                                                  Email = x.Email,
                                                  Institute = x.Institute,
                                                  DesignationId = x.CoachTitleId,
                                                  Notes = x.Notes,
                                                  DesignationName = (x.CoachTitle != null) ? x.CoachTitle.CoachTitle : "",
                                                  SportsId = x.SportsId,
                                                  SportsName = (x.SportsType != null) ? x.SportsType.SportsName : ""
                                              })
                                              .Where(x => x.CoachName.ToLower().Contains(model.SearchText.ToLower()));
            var totalRecords = data.Count();

            if (model.Dir == "asc" && !string.IsNullOrEmpty(model.Field))
            {
                var propertyInfo = typeof(RecruitingCoachModel).GetProperty(model.Field);
                data = data.OrderBy(x => propertyInfo.GetValue(x, null));
            }
            else if (model.Dir == "desc" && !string.IsNullOrEmpty(model.Field))
            {
                var propertyInfo = typeof(RecruitingCoachModel).GetProperty(model.Field);
                data = data.OrderByDescending(x => propertyInfo.GetValue(x, null));
            }
            else
            {
                data = data.OrderBy(x => x.CoachName);
            }

            if (model.ShowAll != 1)
            {
                data = data.Skip((model.PageNumber - 1) * model.PageSize).Take(model.PageSize);
            }

            var recruitingCoachList = data.ToList();

            var resultsdata = new CommonResponseModel();
            resultsdata.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            resultsdata.Data = new RecruitingCoachModel_Pagination
            {
                RecruitingCoachList = recruitingCoachList,
                Pagination = new Pagination
                {
                    PageNumber = model.PageNumber,
                    PageSize = model.PageSize,
                    TotalRecords = totalRecords,
                    TotalPages = (totalRecords + model.PageSize - 1) / model.PageSize
                }
            };
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Authorize]
        [Route("GetRecruitingCoachListV2")]
        // This is working new API for getting Recruiting coach using SP with extra flag "GetFromAllOrganization"
        public async Task<HttpResponseMessage> GetRecruitingCoachListV2([FromUri] RecruitingCoachInputViewModel model)
        {
            if (string.IsNullOrEmpty(model.SearchText))
            {
                model.SearchText = "";
            }

            var data = _organizationViewModelService.GetRecruitingCoaches(model);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpDelete]
        [Authorize]
        [Route("DeleteRecruitingCoach/{id}")]
        public IHttpActionResult DeleteRecruitingCoach(int id)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var model = _recruitingCoachService.Query(x => x.RecruitingCoachId == id)
                                                      .Select().FirstOrDefault();
            if (model == null)
            {
                ModelState.AddModelError("", "No Data found!");
                return BadRequest(ModelState);
            }
            try
            {

                _recruitingCoachService.Delete(model.RecruitingCoachId);
                _unitOfWorkAsync.SaveChanges();
                return Ok();
            }
            catch (Exception ex)
            {
                if (ex is DbUpdateException)
                {
                    ModelState.AddModelError("", "Report to in use!!!. Please review and try again ");
                    return BadRequest(ModelState);
                }
                ModelState.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(ModelState);
            }
        }
        #endregion

        #region OrganizationApp
        [HttpGet]
        [Route("GetOrganizationAPP/{organizationId}")]
        public async Task<HttpResponseMessage> GetOrganizationApp([FromUri] int organizationId)
        {
            var resultsdata = _organizationViewModelService.GetOrganizationApp(organizationId);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("GetPlayerOrganizationAPP/{userId}")]
        public async Task<HttpResponseMessage> GetPlayerOrganizationAPP([FromUri] int userId)
        {
            var requserid = CommonHelper.ReqUserId();
            if (userId == 0)
                userId = requserid;

            var resultsdata = _organizationViewModelService.GetPlayerOrganizationApp(userId);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpPost]
        [Route("SaveOrganizationAPP")]
        public async Task<HttpResponseMessage> SaveOrganizationApp(OrganizationAppInput model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _organizationViewModelService.SaveOrganizationApp(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("DeleteOrganizationAPP/{OrganizationAppId}")]
        public async Task<HttpResponseMessage> DeleteOrganizationApp(int organizationAppId)
        {
            var results = _organizationViewModelService.DeleteOrganizationApp(organizationAppId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        #endregion

        #region CoachApp
        [HttpGet]
        [Route("GetCoachAPP/{userId}")]
        public async Task<HttpResponseMessage> GetCoachApp([FromUri] int userId)
        {

            var resultsdata = _organizationViewModelService.GetCoachApp(userId);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpPost]
        [Route("SaveCoachhAPP")]
        public async Task<HttpResponseMessage> SaveCoachhApp(CoachAppInput model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _organizationViewModelService.SaveCoachApp(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("DeleteCoachAPP/{CoachAppId}")]
        public async Task<HttpResponseMessage> DeleteCoachApp(int coachAppId)
        {
            var results = _organizationViewModelService.DeleteCoachApp(coachAppId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        #endregion

        #region Address
        [HttpGet]
        [Route("GetOrgBillingAddress/{orgId}")]
        public async Task<HttpResponseMessage> GetOrgBillingAddress(int orgId)
        {
            var query = _addressService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == orgId && x.AddressType == (int)(CommonEnums.AddressType.Billing)).Select(x => new CoachUserAddressModel
            {
                AddressId = x.AddressId,
                ApartmentSuite = x.ApartmentSuite,
                City = x.City,
                Country = x.CountryId,
                CountryName = x.Country.CountryName,
                PhoneNumber = x.PhoneNumber,
                Email = x.Email,
                FirstName = x.FirstName,
                LastName = x.LastName,
                StateProvince = x.StateId,
                StateName = x.StateProvince.StateName,
                StreetAddress = x.Address1,
                StreetNumber = x.Address2,
                ZipPostalCode = x.ZipCode,
                AddressTypeId = x.AddressType

            }).OrderByDescending(x => x.AddressId).ToList();
            var data = new List<SelectModel>();
            foreach (var address in query)
            {
                var addressLine = "";
                addressLine += address.FirstName;
                addressLine += " " + address.LastName;
                if (!String.IsNullOrEmpty(address.StreetAddress))
                {
                    addressLine += ", " + address.StreetAddress;
                }
                if (!String.IsNullOrEmpty(address.City))
                {
                    addressLine += ", " + address.City;
                }
                if (!String.IsNullOrEmpty(address.StateName))
                {
                    addressLine += ", " + address.StateName;
                }
                if (!String.IsNullOrEmpty(address.ZipPostalCode))
                {
                    addressLine += " " + address.ZipPostalCode;
                }
                if (!String.IsNullOrWhiteSpace(address.CountryName))
                {
                    addressLine += ", " + address.CountryName;
                }
                data.Add(new SelectModel { Id = address.AddressId, Value = addressLine });
            }

            var outputModel = new CommonResponseModel();
            outputModel.Message = new List<KeyValue>();
            outputModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);
        }
        #endregion

        #region QueuedEmail
        [HttpGet]
        [Route("QueuedEmailGet")]
        public async Task<HttpResponseMessage> QueuedEmailGet([FromUri] OrgQueuedEmailListModel model)
        {
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();
            Validator.TryValidateObject(model, context, results, true);
            CommonResponseModel data;
            if (model.OrganizationId <= 0)
            {
                ModelState.AddModelError("OrganizationId", "Organization id is required");
            }
            if (results.Any())
            {
                data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            if (model.OrganizationId > 0)
            {
                if (!_organizationCoachService.IfUserIsAdmin(Convert.ToInt32(model.OrganizationId), user.UserId))
                {
                    data = new CommonResponseModel
                    {
                        IsError = true,
                        Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid request" } }
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
                }
            }
            var pageNumber = model.PageNumber ?? 1;
            var pageSize = model.PageSize ?? 50;
            model.OrganizationId = model.OrganizationId ?? 0;

            DateTime? startDateValue = model.SearchStartDate;

            DateTime? endDateValue = null;
            if (model.SearchEndDate.HasValue)
                endDateValue = Convert.ToDateTime(model.SearchEndDate).AddDays(1);

            var queuedEmails = _queuedEmailService.SearchEmails(model.SearchFromEmail, model.SearchToEmail,
                startDateValue, endDateValue,
                false, 20, true,
               pageNumber - 1, pageSize, null, model.OrganizationId);




            var gridModel = new DataSourceResult
            {
                Data = queuedEmails,
                Total = queuedEmails.TotalCount
            };

            return Request.CreateResponse(HttpStatusCode.OK, gridModel);

        }
        #endregion

        #region search Org,Player,Coach
        [HttpGet]
        [Route("SearchOrg_Player_Coach")]
        public async Task<HttpResponseMessage> SearchOrg_Player_Coach([FromUri] SearchViewModel model)
        {

            model.PageNumber = model.PageNumber != null ? model.PageNumber : 1;
            model.PageSize = model.PageSize != null ? model.PageSize : 20;
            var context = new ValidationContext(model, null, null);
            var results = new List<ValidationResult>();

            Validator.TryValidateObject(model, context, results, true);
            if (results.Any())
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetValidationResultError(results), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            var resultsdata = _organizationViewModelService.SearchOrg_Player_Coach(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }
        #endregion

        #region OrgGroup
        [HttpGet]
        [Route("GetOrgGroup")]
        public async Task<HttpResponseMessage> GetOrgGroup([FromUri] OrganizationViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;


            var resultsdata = _orgGroupViewModelService.GetOrgGroup(model);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpGet]
        [Route("GetOrgGroupMember")]
        public async Task<HttpResponseMessage> GetOrgGroupMember([FromUri] OrgGroupMemberViewModel model)
        {
            model.PageNumber = model.PageNumber ?? 1;
            model.PageSize = model.PageSize ?? 10;
            model.ShowAll = model.ShowAll;
            var resultsdata = _orgGroupViewModelService.GetOrgGroupMember(model);
            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }



        [HttpPost]
        [Route("SaveOrgGroup")]
        public async Task<HttpResponseMessage> SaveOrgGroup(OrgGroupInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgGroupViewModelService.SaveOrgGroup(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpPost]
        [Route("OrgGroupGuidUpdate")]
        public async Task<HttpResponseMessage> OrgGroupGuidUpdate(OrgGroupGuidUpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgGroupViewModelService.OrgGroupGuidUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("DeleteOrgGroup/{OrgGroupId}/{organizationId}")]
        public async Task<HttpResponseMessage> DeleteOrgGroup(int OrgGroupId, int organizationId)
        {
            var results = _orgGroupViewModelService.DeleteOrgGroup(OrgGroupId, organizationId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }



        [HttpGet]
        [Authorize]
        [Route("GetAllOrgsWithAdminPermission/{orgId}/{isSportsWise}")]
        public async Task<HttpResponseMessage> GetAllOrgsWithAdminPermission(int orgId, bool isSportsWise = false)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var result = _organizationViewModelService.GetAllOrgsWithAdminPermission(orgId, user.UserId, isSportsWise);
            if (!result.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, result);
            return Request.CreateResponse(HttpStatusCode.BadRequest, result);
        }



        #endregion

        #region OrgPaymentSettings

        [HttpGet]
        [Route("GetOrgPaymentSettings/{organizationId}")]
        public async Task<HttpResponseMessage> GetOrgPaymentSettings([FromUri] int organizationId)
        {
            var resultsdata = _orgPaymentSettingViewModelService.GetOrgPaymentSetting(organizationId);

            if (!resultsdata.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, resultsdata);
            return Request.CreateResponse(HttpStatusCode.BadRequest, resultsdata);
        }

        [HttpPost]
        [Route("SaveOrgPaymentSettings")]
        public async Task<HttpResponseMessage> SaveOrgPaymentSettings(OrgPaymentSettingViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _orgPaymentSettingViewModelService.SaveOrgPaymentSetting(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        [HttpDelete]
        [Route("DeleteOrgPaymentSetting/{orgPaymentSettingId}")]
        public async Task<HttpResponseMessage> DeleteOrgPaymentSetting(int orgPaymentSettingId)
        {
            var results = _orgPaymentSettingViewModelService.DeleteOrgPaymentSetting(orgPaymentSettingId);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }
        #endregion

        [HttpGet]
        [Route("GetPPNTransactionFee/{organizationId}")]
        public async Task<HttpResponseMessage> GetPPNTransactionFee([FromUri] int organizationId)
        {
            var data = _organizationViewModelService.GetPPNTransactionFee(organizationId);
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        #region Bank Account

        [HttpGet]
        [Route("GetBankAccountList")]
        public async Task<HttpResponseMessage> GetBankAccountList([FromUri] int orgId)
        {
            var data = _organizationViewModelService.GetBankAccountList(orgId);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("GetBankAccountById")]
        public async Task<HttpResponseMessage> GetBankAccountById([FromUri] int bankAccountId)
        {
            var data = _organizationViewModelService.GetBankAccountById(bankAccountId);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Authorize]
        [Route("UpdateBankAccount")]
        public async Task<HttpResponseMessage> UpdateBankAccount(BankAccount_UpdateInputViewModel model)
        {
            var result = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                result = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var data = _organizationViewModelService.UpdateBankAccount(model);

            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpDelete]
        [Authorize]
        [Route("DeleteBankAccount/{bankAccountId}")]
        public async Task<HttpResponseMessage> DeleteBankAccount(int bankAccountId)
        {
            var result = new CommonResponseModel();
            if (bankAccountId == 0)
            {
                result = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid bank account" } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var data = _organizationViewModelService.DeleteBankAccountById(bankAccountId);

            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
        #endregion

        #region Org Shared File
        [HttpPost]
        [Authorize]
        [Route("SaveOrgSharedFile")]
        public async Task<HttpResponseMessage> SaveOrgSharedFile()
        {
            OrgSharedFileViewModel doc = null;


            FileInfo uploadedFileInfo = null;
            var actualDocPath = string.Empty;
            try
            {
                //define temporary relative Path
                string relativePath = "~/OrgSharedFiles";
                string sharedFilePath = HttpContext.Current.Server.MapPath(relativePath);
                var provider = GetMultipartProvider(sharedFilePath);
                var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);
                if (multiPartResult.FileData.Any())
                {
                    var originalFileName = GetDeserializedFileName(multiPartResult.FileData.First());
                    //var mimeType = UtilityHelpers.GetContentType(originalFileName);
                    var allowedExtensions = new string[] { ".jpeg", ".jpg", ".png", ".xls", ".xlsx", ".pdf", ".doc", ".docx", ".ppt", ".pptx" };
                    var extension = Path.GetExtension(originalFileName);
                    if (extension == null || !allowedExtensions.Contains(extension.ToLower()))
                    {
                        File.Delete(multiPartResult.FileData.First().LocalFileName);
                        ModelState.AddModelError("", "File type is not allowed.");
                        var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);

                    }
                    uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
                    if (uploadedFileInfo.Length > 5242880) // file size should not be greater than 5 MB
                    {
                        uploadedFileInfo.Delete();
                        ModelState.AddModelError("", "File size should not exceed 5MB.");
                        var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                    }
                    var serverFileName = Guid.NewGuid().ToString() + extension;
                    actualDocPath = relativePath + "/" + serverFileName;
                }

                if (multiPartResult.FormData.HasKeys())
                {
                    doc = (OrgSharedFileViewModel)GetModelFromQueryString<OrgSharedFileViewModel>(multiPartResult.FormData.ToString());
                    if (multiPartResult.FileData.Any())
                    {

                        var shareWith = multiPartResult.FormData["ShareWith"];

                        int fileId = Convert.ToInt32(multiPartResult.FormData["FileId"]);
                        if (fileId > 0)
                        {
                            doc.IsOverrideDoc = true;
                            string filePath = doc.FilePath; // Existing filepath is provided from UI to override the file
                            if (!string.IsNullOrEmpty(filePath))
                            {
                                var fileLocation = CommonHelper.GetApiRootUrl() + filePath;
                                if (File.Exists(fileLocation))
                                {
                                    File.Delete(fileLocation);
                                }
                            }
                        }

                        doc.Filename = GetDeserializedFileName(multiPartResult.FileData.First());
                        doc.FilePath = actualDocPath.Replace("~", "");
                        doc.FileExtension = Path.GetExtension(doc.Filename);
                        doc.DisplayName = Path.GetFileNameWithoutExtension(doc.Filename);
                        doc.ShareWith = shareWith;
                    }
                }

                if (doc == null)
                {
                    ModelState.AddModelError("", "Not a valid model");
                    var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                if (!string.IsNullOrEmpty(actualDocPath))
                    doc.IsOverrideDoc = false;

            }
            catch (Exception ex)
            {
                ModelState.AddModelError("InnerException", CommonHelper.ExceptionMessage());
                return Request.CreateResponse(HttpStatusCode.BadRequest, ModelState);
            }

            var data = _organizationViewModelService.SaveOrgSharedFile(doc);
            if (data.IsError)
            {
                if (uploadedFileInfo != null)
                    uploadedFileInfo.Delete();
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }

            // Create a copy of original file and delete temporary file.
            if (uploadedFileInfo != null)
            {
                uploadedFileInfo.CopyTo(HttpContext.Current.Server.MapPath(actualDocPath), true);
                uploadedFileInfo.Delete();
            }
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpPost]
        [Authorize]
        [Route("UpdateOrgSharedFile")]
        public async Task<HttpResponseMessage> UpdateOrgSharedFile(OrgSharedFileViewModel model)
        {
            try
            {
                var uri = WebConfigurationManager.AppSettings["ApiURL"];
                if (model.FilePath != "")
                {
                    model.FilePath = model.FilePath.Replace(uri, "");
                }
                var data = _organizationViewModelService.SaveOrgSharedFile(model);
                if (data.IsError == false)
                    return Request.CreateResponse(HttpStatusCode.OK, data);
                else
                    return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            catch (Exception ex)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, new CommonResponseModel() { IsError = true, Message = new List<KeyValue>() { new KeyValue() { Key = "exception", Value = ex.Message.ToString() } } });
            }


        }

        [HttpDelete]
        [Authorize]
        [Route("DeleteOrgSharedFile")]
        public async Task<HttpResponseMessage> DeleteOrgSharedFile([FromUri] OrgSharedFileDeleteViewModel model)
        {
            var result = new CommonResponseModel();
            if (!ModelState.IsValid)
            {
                result = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Invalid Model." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var data = _organizationViewModelService.DeleteOrgSharedFile(model);

            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        /// <summary>
        /// Get all the files related to Organization
        /// </summary>
        /// <returns>Http Response Message</returns>
        [HttpGet]
        [Authorize]
        [Route("GetOrgSharedFiles/{orgId}/{userId?}")]
        public async Task<HttpResponseMessage> GetOrgSharedFiles(int orgId = 0, int? userId = 0)
        {
            var result = new CommonResponseModel();
            if (orgId == 0)
            {
                result = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "You are not linked to any organization." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, result);
            }

            var data = _organizationViewModelService.GetOrgSharedFiles(orgId, userId);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }


        [HttpGet]
        [Route("GetOrgSharedFileById/{fileId}/{orgId}")]
        public async Task<HttpResponseMessage> GetOrgSharedFileById(int fileId = 0, int orgId = 0)
        {

            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var response = new CommonResponseModel();
            if (orgId == 0)
            {
                response = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = "You are not linked to any organization." } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            var data = _organizationViewModelService.GetOrgSharedFileById(fileId, orgId);
            if (data.Data == null)
                return this.Request.CreateResponse(HttpStatusCode.NotFound,
                    "The document does not exist or you do not have sufficient permission to access it.");

            var fileData = (OrgSharedFileGetModel)data.Data;

            var path = HttpContext.Current.Server.MapPath("~/" + fileData.FileLocation);
            var result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
            {
                FileName = Path.GetFileName(fileData.FileLocation)
            };
            return result;
        }


        #endregion

        #region Message Snippet

        [HttpGet]
        [Route("GetMessageSnippetList/{orgId}")]
        public async Task<HttpResponseMessage> GetMessageSnippetList(int orgId)
        {
            var data = _organizationViewModelService.GetMessageSnippetList(orgId);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);

        }

        [HttpPost]
        [Route("SaveMessageSnippet")]
        public async Task<HttpResponseMessage> SaveMessageSnippet(MessageSnippet_UpdateViewModel model)
        {
            var data = _organizationViewModelService.UpdateMessageSnippet(model);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpDelete]
        [Route("DeleteMessageSnippet/{snippetId}/{orgId?}")]
        public async Task<HttpResponseMessage> DeleteMessageSnippet(int snippetId, int? orgId = null)
        {
            var data = _organizationViewModelService.DeleteMessageSnippet(snippetId, orgId);
            if (data.IsError)
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        #endregion

        #region OrgAccessToken

        [HttpGet]
        [Route("GetOrgAccessToken/{organizationId}/{isNewToken?}")]
        public async Task<HttpResponseMessage> GetOrgAccessToken(int organizationId, bool isNewToken = false)
        {
            var data = _organizationViewModelService.GetOrgAccessToken(organizationId, isNewToken);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("UpdateOrgAccessToken")]
        public async Task<HttpResponseMessage> UpdateOrgAccessToken(OrgAccessToken_UpdateViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var data = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, data);
            }
            var results = _organizationViewModelService.OrgAccessTokenUpdate(model);
            if (!results.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, results);
            return Request.CreateResponse(HttpStatusCode.BadRequest, results);
        }

        #endregion

        #region LeaderBoard
        [HttpGet]
        [Route("LeaderBoardGameStatLookupGet/{organizationId}/{sportsId?}")]
        public async Task<HttpResponseMessage> LeaderBoardGameStatLookupGet(int organizationId = 0, int sportsId = 0)
        {
            var data = _orgLeaderBoardViewModelService.GameStatLookupGet(organizationId, sportsId);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpPost]
        [Route("OrgLeaderBoardSettingUpdate")]
        public async Task<HttpResponseMessage> OrgLeaderBoardSettingUpdate(OrgLeaderBoardSettingInputViewModel model)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardSettingUpdate(model);
            if (!data.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, data);
            return Request.CreateResponse(HttpStatusCode.BadRequest);
        }
        [HttpDelete]
        [Route("OrgLeaderBoardSettingDelete/{orgLeaderBoardSettingId}")]
        public async Task<HttpResponseMessage> OrgLeaderBoardSettingDelete(int orgLeaderBoardSettingId)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var model = new OrgLeaderBoardSettingInputViewModel();
            model.OrgLeaderBoardSettingId = orgLeaderBoardSettingId;
            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardSettingUpdate(model, true);
            if (!data.IsError)
                return Request.CreateResponse(HttpStatusCode.OK, data);
            return Request.CreateResponse(HttpStatusCode.BadRequest);
        }
        [HttpGet]
        [Route("OrgLeaderBoardSettingGet")]
        // [CacheOutput(ClientTimeSpan = 30)]
        public async Task<HttpResponseMessage> OrgLeaderBoardSettingGet([FromUri]OrgLeaderBoardSettingGetParms parms)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }

            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardSettingGet(parms.OrganizationId ?? 0, parms.SeasonTeamId ?? 0);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("OrgLeaderBoardGet")]
        //[CacheOutput(ClientTimeSpan = 120)]
        public async Task<HttpResponseMessage> OrgLeaderBoardGet([FromUri]OrgLeaderBoardGetInputModel parms)
        {
            var rootUrl = WebConfigurationManager.AppSettings["ApiURL"];

            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardGet(parms, rootUrl);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }
        [HttpGet]
        [Route("OrgLeaderBoardGetByType")]
        // [CacheOutput(ClientTimeSpan = 60)]
        public async Task<HttpResponseMessage> OrgLeaderBoardGetByType([FromUri]OrgLeaderBoardGetByTypeInputModel parms)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardGetByType(parms);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("PlayerOrganizationGet")]
        // [CacheOutput(ClientTimeSpan = 60)]
        public async Task<HttpResponseMessage> PlayerOrganizationGet([FromUri]OrgLeaderBoardGetByTypeInputModel parms)
        {
            if (!ModelState.IsValid)
            {
                var dataerror = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, dataerror);
            }
            var data = _orgLeaderBoardViewModelService.OrgLeaderBoardGetByType(parms);
            return Request.CreateResponse(HttpStatusCode.OK, data);
        }

        [HttpGet]
        [Route("PlayerOrganizationListGet/{userId}")]
        public async Task<HttpResponseMessage> PlayerOrganizationListGet(int? userId = 0)
        {
            try
            {
                var rootUrl = WebConfigurationManager.AppSettings["ApiURL"];

                var _user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
                if (userId == null || userId == 0)
                {
                    userId = _user.UserId;
                }

                var data = _organizationInfoService.PlayerOrganizationList(userId ?? 0, rootUrl);
                var commonResponseModel = new CommonResponseModel();
                if (data.Count > 0)
                {
                    commonResponseModel.Data = data;
                }
                return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
            }
            catch (Exception ex)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest, ex.Message);
            }
        }



        #endregion


        [HttpGet]
        [Route("CheckPlayerProfileEditPermission/{orgId}/{playerUserId}")]
        public async Task<HttpResponseMessage> CheckPlayerProfileEditPermission(int orgId = 0, int playerUserId = 0)
        {
            try
            {
                var reqUserId = CommonHelper.ReqUserId();
                var response = new CommonResponseModel();

                if (playerUserId == 0)
                {
                    response.IsError = true;
                    response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Player is not found." } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                if (orgId == 0)
                {
                    response.IsError = true;
                    response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization is not found." } };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }

                var data = _organizationInfoService.CheckPlayerProfileEditPermission(playerUserId, orgId, reqUserId);
                response.Data = data;
                if (response.IsError == false)
                {
                    return Request.CreateResponse(HttpStatusCode.OK, response);
                }
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            catch (Exception ex)
            {
                return Request.CreateResponse(HttpStatusCode.BadRequest);
            }
        }

        // Player login - get admin & executive coach list of orgs in which player has joined
        [HttpGet]
        [Route("GetCoachListofOrg/{orgId}")]
        public async Task<HttpResponseMessage> GetCoachListofOrg(int orgId = 0)
        {

            var userId = CommonHelper.ReqUserId();
            var response = new CommonResponseModel();

            if (orgId == 0)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Organization not found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            var data = _organizationInfoService.GetCoachListofOrg(userId, orgId);
            if (data == null)
            {
                response.IsError = true;
                response.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "No data found." } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            response.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, response);
        }

        [HttpGet]
        [Route("getparentorgcontactinfo")]
        public async Task<HttpResponseMessage> GetParentOrgContactInfo([FromUri] int? userId = 0, int orgId = 0)
        {
            try
            {
                var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

                var _userId = user.UserId;
                if (userId > 0)
                {
                    _userId = userId ?? 0;
                }
                var data = _organizationInfoService.GetParentOrgContactInfo(_userId, orgId);
                var resultModel = new CommonResponseModel();
                foreach (var item in data)
                {
                    if (string.IsNullOrEmpty(item.ParentOrgPhoneNumber))
                        item.ParentOrgPhoneNumber = "NA";
                }
                resultModel.Data = data;
                resultModel.Message = new List<KeyValue> { new KeyValue() { Key = "", Value = "Success" } };
                return Request.CreateResponse(HttpStatusCode.OK, resultModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorModel = new CommonResponseModel();
                errorModel.IsError = true;
                errorModel.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorModel);
            }
        }

        [HttpGet]
        [Route("PartnerList")]
        public async Task<HttpResponseMessage> PartnerList()
        {
            var getPartners = _partnerService.Query().Select().Where(x => x.IsActive == true).ToList();
            List<PartnersViewModel> data = new List<PartnersViewModel>();
            foreach (var item in getPartners)
            {
                PartnersViewModel model = new PartnersViewModel();
                model.PartnerId = item.PartnerId;
                model.PartnerName = item.PartnerName;
                model.Email = item.Email;
                model.Description = item.Description;
                model.Phone = item.Phone;
                model.URL = item.URL;
                data.Add(model);
            }
            var commonResponseModel = new CommonResponseModel();
            commonResponseModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
        }

        [HttpPost]
        [Route("UserContactedPartner")]
        public void UserContactedPartner(PartnerGeneralInfo info)
        {
            var userId = CommonHelper.ReqUserId();

            if (info.PartnerId == null || info.PartnerId <= 0)
                return;

            var partnerdata = _partnerService.Find(info.PartnerId);

            PartnersContactedDetails model = new PartnersContactedDetails();

            var data = _userProfileService.GetUserBasicInfo(userId);
            model.UserId = userId;
            model.FullNameContactedBy = data.FullName;
            model.UserEmail = data.UserEmail;
            model.UserPhone = data.UserPhone;
            model.Partnerid = info.PartnerId;
            model.ContactedPartner = partnerdata.PartnerName;
            model.ByText = info.ByText;
            model.ByCall = info.ByCall;
            model.ByEmail = info.ByEmail ?? false;
            model.ContactedDate = DateTime.UtcNow;
            model.UserType = data.UserType;

            _userContactedPartnerService.Insert(model);
            _unitOfWorkAsync.SaveChanges();

            PartnersContactedDetailsEmailViewModel notification = new PartnersContactedDetailsEmailViewModel();
            notification.UserEmail = data.UserEmail;
            notification.PartnerEmail = partnerdata.Email;
            notification.UserFullName = data.FullName;
            notification.UserPhone = data.UserPhone;
            notification.PartnerName = partnerdata.PartnerName;
            notification.UserType = data.UserType;
            if (info.ByCall == true)
                notification.CommunicationMethod = "By Call";
            else if (info.ByText == true)
                notification.CommunicationMethod = "By Text";
            _orgMembershipNotificationViewModelService.UserContactedPartnerNotification(notification);
        }

        [HttpGet]
        [Route("GetMobileAppUpdates")]
        public async Task<HttpResponseMessage> GetMobileAppUpdates([FromUri] GetMobileAppUpdatesModel model)
        {
            int pageNumber, pageSize, showAll;

            if (model == null)
            {
                pageNumber = 1;
                pageSize = 10;
                showAll = 0;
            }
            else
            {
                pageNumber = model.pageNumber ?? 1;
                pageSize = model.pageSize ?? 10;
                showAll = model.showAll ?? 0;
            }

            var data = _organizationInfoService.GetMobileAppUpdates(pageNumber, pageSize, showAll);
            var commonResponseModel = new CommonResponseModel();
            commonResponseModel.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
        }

        [HttpPost]
        [Route("SendSystemPushNotifications")]
        public async Task<HttpResponseMessage> SendSystemPushNotifications(string code)
        {
            var commonResponseModel = new CommonResponseModel();
            if (!string.IsNullOrEmpty(code))
            {
                var data = _organizationInfoService.GetDetailsToSendPushNotification(code);

                if (data.Any())
                {
                    foreach (var item in data)
                    {
                        var model = new GeneralSystemPushNotificationForUsers
                        {
                            UserId = item.UserId,
                            Title = item.Title,
                            TextMobile = item.TextMobile,
                            SmartphonePlatform = item.SmartphonePlatform
                        };

                        _licenseNotificationViewModelService.SendSystemNotificationsForUsers(model);

                        _organizationInfoService.UpdateSendSystemPushNotificationStatus(item.NotificationId);
                    }

                    commonResponseModel.IsError = false;
                    commonResponseModel.IsPartialError = false;
                    return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
                }
            }

            commonResponseModel.MsgCode = "Code cannot be null or empty";
            return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
        }

        /*
         Here value are
         code  = appudate or APPUPDATE (can be any - no case sensitive)
         AppVersion = 3 (it must be integer value and this value must be submitted while publishing app)
         SmartphonePlatform = android or ios (in lowercase letters) - must be entered one by one for android and ios users separately
         */
        [HttpPost]
        [Route("SendNewAppAvailablePushNotifications")]
        public async Task<HttpResponseMessage> SendNewAppAvailablePushNotifications(string code, int AppVersion, string SmartphonePlatform)
        {
            code = code.ToLower();

            var commonResponseModel = new CommonResponseModel();
            if (code != "appupdate")
            {
                commonResponseModel.MsgCode = "Invalid code! Try again";
                return Request.CreateResponse(HttpStatusCode.BadRequest, commonResponseModel);
            }

            if (string.IsNullOrEmpty(SmartphonePlatform))
            {
                commonResponseModel.MsgCode = "SmartphonePlatform cannot be null or empty";
                return Request.CreateResponse(HttpStatusCode.BadRequest, commonResponseModel);
            }

            if (SmartphonePlatform != "android" && SmartphonePlatform != "ios")
            {
                commonResponseModel.MsgCode = "SmartphonePlatform must be either 'android' or 'ios' (in all lowercase)";
                return Request.CreateResponse(HttpStatusCode.BadRequest, commonResponseModel);
            }

            if (AppVersion <= 0)
            {
                commonResponseModel.MsgCode = "AppVersion must be greater than zero";
                return Request.CreateResponse(HttpStatusCode.BadRequest, commonResponseModel);
            }

            var data = _organizationInfoService.GetDetailsToSendNewAppPushNotification(code, AppVersion, SmartphonePlatform);

            if (data.Any())
            {
                foreach (var item in data)
                {
                    var model = new GeneralSystemPushNotificationForUsers
                    {
                        UserId = item.UserId,
                        Title = item.Title,
                        TextMobile = item.TextMobile,
                        SmartphonePlatform = item.SmartphonePlatform,
                        ActionType = code
                    };

                    _licenseNotificationViewModelService.SendSystemNotificationsForUsers(model);

                    _organizationInfoService.UpdateSendSystemPushNotificationStatus(item.NotificationId);
                }
            }

            commonResponseModel.IsError = false;
            commonResponseModel.IsPartialError = false;
            return Request.CreateResponse(HttpStatusCode.OK, commonResponseModel);
        }
    }
}