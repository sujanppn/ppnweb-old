using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using PPN.API.Controllers;
using Repository.Pattern.UnitOfWork;
using PPN.Service.User;
using PPN.Service;
using PPN.Service.Lookups;
using PPN.Service.Sports;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.API.ViewModelService;
using PPN.API.Providers;
using PPN.API.Models;
using Moq;

namespace PPN.API.Tests.Controllers
{
    [TestClass]
    public class ProfileControllerTest
    {
        private Mock<IUnitOfWorkAsync> _unitOfWorkAsyncMock;
        private Mock<IMemberTypeService> _memberTypeServiceMock;
        //private ICountryService _countryService;
        //private IUserProfileService _userProfileService;
        //private IAddressService _addressService;
        //private IFamilyInfoService _familyInfoService;
        //private IAcademicInfoService _academicInfoService;
        //private IPreviousTeamService _previousTeamService;
        //private IPlayerCollegeChoiceService _playerCollegeChoiceService;
        //private IUserAgentService _userAgentService;
        //private IUserDocService _userDocService;
        //private IPlayerPositionService _playerPositionService;
        //private IPlayerDraftService _playerDraftService;
        //private IPlayerHitterTypeService _playerHitterTypeService;
        //private IHitterTypeService _hitterTypeService;
        //private IPositionService _positionService;
        //private ISportsTypeService _sportsTypeService;
        //private IDocSharedWithService _docSharedWithService;
        //private IPlayerDominantSideService _playerDominantSideService;
        //private ISportsDominantPlaceService _sportsDominantPlaceService;
        //private IPreviousPositionService _previousPositionService;
        //private IUserLicenseService _userLicenseService;
        //private IAvailableStateService _availableStateService;
        //private IUserUnavailableNoteService _userUnavailableNoteService;
        //private IOrgInvitationService _orgInvitationService;
        //private IOrganizationInfoService _organizationInfoService;
        //private INotificationTemplateService _notificationTemplateService;
        //private IDocumentTypeService _documentTypeService;
        //private INotificationViewModelService _notificationViewModelService;


        [TestInitialize]
        public void Initialize()
        {

            _memberTypeServiceMock = new Mock<IMemberTypeService>();
            //objController = new CountryController(_countryServiceMock.Object);
            //listCountry = new List<Country>() {
            // new Country() { Id = 1, Name = "US" },
            // new Country() { Id = 2, Name = "India" },
            // new Country() { Id = 3, Name = "Russia" }
            //};
        }
        //public ProfileControllerTest(IUnitOfWorkAsync unitOfWorkAsync, ISportsTypeService sportsTypeService, IUserProfileService userProfileService,
        //    IAddressService addressService, IFamilyInfoService familyInfoService, IAcademicInfoService academicInfoService, IPreviousTeamService previousTeamService,
        //    IPlayerCollegeChoiceService playerCollegeChoiceService, IUserAgentService userAgentService, IUserDocService userDocService, IPlayerPositionService playerPositionService,
        //    IPlayerDraftService playerDraftService, IPlayerHitterTypeService playerHitterTypeService, IHitterTypeService hitterTypeService, IPositionService positionService, IDocSharedWithService docSharedWithService, IPlayerDominantSideService playerDominantSideService,
        //    ISportsDominantPlaceService sportsDominantPlaceService, IPreviousPositionService previousPositionService, IUserLicenseService userLicenseService,
        //    IAvailableStateService availableStateService,
        //    IUserUnavailableNoteService userUnavailableNoteService, IOrgInvitationService orgInvitationService, IOrganizationInfoService organizationInfoService,
        //    INotificationTemplateService notificationTemplateService, IDocumentTypeService documentTypeService,
        //    INotificationViewModelService notificationViewModelService)
        //{
        //    _unitOfWorkAsync = unitOfWorkAsync;
        //    _userProfileService = userProfileService;
        //    _addressService = addressService;
        //    _familyInfoService = familyInfoService;
        //    _academicInfoService = academicInfoService;
        //    _previousTeamService = previousTeamService;
        //    _playerCollegeChoiceService = playerCollegeChoiceService;
        //    _userAgentService = userAgentService;
        //    _userDocService = userDocService;
        //    _playerPositionService = playerPositionService;
        //    _playerDraftService = playerDraftService;
        //    _playerHitterTypeService = playerHitterTypeService;
        //    _hitterTypeService = hitterTypeService;
        //    _positionService = positionService;
        //    _sportsTypeService = sportsTypeService;
        //    _docSharedWithService = docSharedWithService;
        //    _playerDominantSideService = playerDominantSideService;
        //    _sportsDominantPlaceService = sportsDominantPlaceService;
        //    _previousPositionService = previousPositionService;
        //    _userLicenseService = userLicenseService;
        //    _availableStateService = availableStateService;
        //    _userUnavailableNoteService = userUnavailableNoteService;
        //    _orgInvitationService = orgInvitationService;
        //    _organizationInfoService = organizationInfoService;
        //    _notificationTemplateService = notificationTemplateService;
        //    _documentTypeService = documentTypeService;
        //    _notificationViewModelService = notificationViewModelService;
        //}
        //[TestMethod]
        //public void TestMethod1()
        //{
        //    ProfileController profileController = new ProfileController(_unitOfWorkAsync, _sportsTypeService, _userProfileService,
        //    _addressService, _familyInfoService, _academicInfoService, _previousTeamService,
        //    _playerCollegeChoiceService, _userAgentService, _userDocService, _playerPositionService,
        //    _playerDraftService, _playerHitterTypeService, _hitterTypeService, _positionService, _docSharedWithService, _playerDominantSideService,
        //    _sportsDominantPlaceService, _previousPositionService, _userLicenseService,
        //    _availableStateService,
        //    _userUnavailableNoteService, _orgInvitationService, _organizationInfoService,
        //    _notificationTemplateService, _documentTypeService,
        //    _notificationViewModelService);
        //}
    }
}
