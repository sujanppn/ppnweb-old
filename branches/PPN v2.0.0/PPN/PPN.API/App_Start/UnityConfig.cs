using System;
using Microsoft.Practices.Unity;
using Repository.Pattern.DataContext;
using Repository.Pattern.Ef6;
using Repository.Pattern.Ef6.Factories;
using Repository.Pattern.Repositories;
using Repository.Pattern.UnitOfWork;
using PPN.Entities;
using PPN.Entities.Models;
using PPN.Entities.Models.Coach;
using PPN.Entities.Models.Lookups;
using PPN.Service;
using PPN.Entities.Models.Measurement;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.User;
using PPN.Service.Lookups;
using PPN.Service.Payment;
using PPN.Service.User;
using PPN.Service.Organization;
using PPN.Service.Scheduler;
using PPN.Entities.Models.Scheduler;
using PPN.Service.Coach;
using PPN.Entities.Models.Notification;
using PPN.Service.Notification;
using PPN.Service.Sports;
using PPN.API.Models;
using PPN.Service.Common;
using PPN.Service.Message;
using PPN.API.ViewModelService;
using PPN.API.Providers;
using PPN.Entities.Models.Help;
using PPN.Service.Help;
using PPN.Entities.Models.ProgramBuilder;
using PPN.Service.GameManagement;
using PPN.Service.ProgramBuilder;
using PPN.Service.Measurement;
using PPN.Service.Reports;
using PPN.Service.Kpm;
using PPN.Service.Contract;
using PPN.Service.Survey;
using PPN.Entities.Models.Survey;
using PPN.Service.Discount;
using PPN.Service.License;
using PPN.Service.Reservation;
using System.Web;
using PPN.Service.SalesAgent;
using PPN.API.ViewModelService.Notification;
using PPN.Service.ModulePermission;
using PPN.API.ViewModelService.ModulePermission;
using PPN.Service.OrgOccasion;
using PPN.API.ViewModelService.Setting;
using PPN.Service.Setting;
using PPN.API.ViewModelService.Parent;
using PPN.Service.Parent;
using PPN.API.ViewModelService.Chat;
using PPN.Service.Chat;
using PPN.Service.ExternalLogin;
using PPN.Service.HitterHandicap;
using PPN.API.ViewModelService.HitterHandicap;
using PPN.API.Areas.Admin.ViewModelServices;
using PPN.Service.Partner;
using PPN.Entities.Models.Partner;
namespace PPN.API.App_Start
{
    /// <summary>
    /// Specifies the Unity configuration for the main container.
    /// </summary>
    public class UnityConfig
    {
        #region Unity Container
        private static Lazy<IUnityContainer> container = new Lazy<IUnityContainer>(() =>
        {
            var container = new UnityContainer();
            RegisterTypes(container);
            return container;
        });

        /// <summary>
        /// Gets the configured Unity container.
        /// </summary>
        public static IUnityContainer GetConfiguredContainer()
        {
            return container.Value;
        }
        #endregion

        /// <summary>Registers the type mappings with the Unity container.</summary>
        /// <param name="container">The unity container to configure.</param>
        /// <remarks>There is no need to register concrete types such as controllers or API controllers (unless you want to 
        /// change the defaults), as Unity allows resolving a concrete type even if it was not previously registered.</remarks>
        public static void RegisterTypes(IUnityContainer container)
        {
            // NOTE: To load from web.config uncomment the line below. Make sure to add a Microsoft.Practices.Unity.Configuration to the using statements.
            // container.LoadConfiguration();
            // TODO: Register your types here
            // container.RegisterType<IProductRepository, ProductRepository>();
            container.RegisterType<IDataContextAsync, PPNContext>(new PerRequestLifetimeManager())
                .RegisterType<IRepositoryProvider, RepositoryProvider>(new PerRequestLifetimeManager(),
                    new InjectionConstructor(new object[] { new RepositoryFactories() }))
                .RegisterType<IUnitOfWorkAsync, UnitOfWork>(new PerRequestLifetimeManager())
                .RegisterType<IRepositoryAsync<UserInfo>, Repository<UserInfo>>()
                .RegisterType<IRepositoryAsync<Country>, Repository<Country>>()
                .RegisterType<IRepositoryAsync<StateProvince>, Repository<StateProvince>>()

                .RegisterType<IRepositoryAsync<MemberStatus>, Repository<MemberStatus>>()
                .RegisterType<IRepositoryAsync<AvailableState>, Repository<AvailableState>>()
                .RegisterType<IRepositoryAsync<MemberType>, Repository<MemberType>>()
                .RegisterType<IRepositoryAsync<MembershipType>, Repository<MembershipType>>()
                .RegisterType<IRepositoryAsync<UserQuestion>, Repository<UserQuestion>>()
                .RegisterType<IRepositoryAsync<UserQuestionAns>, Repository<UserQuestionAns>>()
                .RegisterType<IRepositoryAsync<Position>, Repository<Position>>()
                .RegisterType<IRepositoryAsync<Ethnicity>, Repository<Ethnicity>>()
                .RegisterType<IRepositoryAsync<Address>, Repository<Address>>()
                .RegisterType<IRepositoryAsync<VerifyToken>, Repository<VerifyToken>>()
                .RegisterType<IRepositoryAsync<EventModel>, Repository<EventModel>>()
                .RegisterType<IRepositoryAsync<EventType>, Repository<EventType>>()
                .RegisterType<IRepositoryAsync<ProgramType>, Repository<ProgramType>>()
                .RegisterType<IRepositoryAsync<TeamSkillLevel>, Repository<TeamSkillLevel>>()
                .RegisterType<IRepositoryAsync<Guardian>, Repository<Guardian>>()
                .RegisterType<IRepositoryAsync<UserLibrary>, Repository<UserLibrary>>()
                .RegisterType<IRepositoryAsync<BracketLibrary>, Repository<BracketLibrary>>()

                .RegisterType<IRepositoryAsync<MeasurementMap>, Repository<MeasurementMap>>()
                .RegisterType<IRepositoryAsync<MeasurementType>, Repository<MeasurementType>>()
                .RegisterType<IRepositoryAsync<MeasurementUnit>, Repository<MeasurementUnit>>()
                .RegisterType<IRepositoryAsync<OrganizationInfo>, Repository<OrganizationInfo>>()

                .RegisterType<IRepositoryAsync<SportsType>, Repository<SportsType>>()
                .RegisterType<IRepositoryAsync<SportsDominantPlace>, Repository<SportsDominantPlace>>()
                .RegisterType<IRepositoryAsync<PlayerDominantSide>, Repository<PlayerDominantSide>>()

                .RegisterType<IRepositoryAsync<UserProfile>, Repository<UserProfile>>()

                .RegisterType<IRepositoryAsync<UnverifiedPlayer>, Repository<UnverifiedPlayer>>()

                .RegisterType<IRepositoryAsync<AgeGroup>, Repository<AgeGroup>>()

                .RegisterType<IRepositoryAsync<LicenseType>, Repository<LicenseType>>()
                .RegisterType<IRepositoryAsync<EditionCategory>, Repository<EditionCategory>>()
                .RegisterType<IRepositoryAsync<UserDoc>, Repository<UserDoc>>()
                .RegisterType<IRepositoryAsync<DocumentType>, Repository<DocumentType>>()
                .RegisterType<IRepositoryAsync<Relation>, Repository<Relation>>()
                .RegisterType<IRepositoryAsync<FamilyInfo>, Repository<FamilyInfo>>()
                .RegisterType<IRepositoryAsync<AcademicInfo>, Repository<AcademicInfo>>()
                .RegisterType<IRepositoryAsync<PreviousTeam>, Repository<PreviousTeam>>()
                .RegisterType<IRepositoryAsync<PlayerCollegeChoice>, Repository<PlayerCollegeChoice>>()
                .RegisterType<IRepositoryAsync<UserAgent>, Repository<UserAgent>>()
                .RegisterType<IRepositoryAsync<PlayLevel>, Repository<PlayLevel>>()
                .RegisterType<IRepositoryAsync<PlayerPosition>, Repository<PlayerPosition>>()
                .RegisterType<IRepositoryAsync<PlayerDraft>, Repository<PlayerDraft>>()
                .RegisterType<IRepositoryAsync<HitterType>, Repository<HitterType>>()
                .RegisterType<IRepositoryAsync<PlayerHitterType>, Repository<PlayerHitterType>>()
                .RegisterType<IRepositoryAsync<CoachSportsInfo>, Repository<CoachSportsInfo>>()
                .RegisterType<IRepositoryAsync<DocSharedWith>, Repository<DocSharedWith>>()
                .RegisterType<IRepositoryAsync<PreviousPosition>, Repository<PreviousPosition>>()
                .RegisterType<IRepositoryAsync<UserUnavailableNote>, Repository<UserUnavailableNote>>()
                .RegisterType<IRepositoryAsync<AuthRefreshToken>, Repository<AuthRefreshToken>>()
                .RegisterType<IRepositoryAsync<MobileDevice>, Repository<MobileDevice>>()
                .RegisterType<IRepositoryAsync<Bhag>, Repository<Bhag>>()
                .RegisterType<IRepositoryAsync<BhagMilestone>, Repository<BhagMilestone>>()
                .RegisterType<IRepositoryAsync<BiometricInformation>, Repository<BiometricInformation>>()
                .RegisterType<IRepositoryAsync<BioMeasurement>, Repository<BioMeasurement>>()
                .RegisterType<IRepositoryAsync<BioMeasurementDetails>, Repository<BioMeasurementDetails>>()
                .RegisterType<IRepositoryAsync<BioCategory>, Repository<BioCategory>>()
                //  .RegisterType<IRepositoryAsync<LicenseSubType>, Repository<LicenseSubType>>()
                .RegisterType<IRepositoryAsync<PlayerImport>, Repository<PlayerImport>>()

                .RegisterType<IRepositoryAsync<Uniforms>, Repository<Uniforms>>()
                .RegisterType<IRepositoryAsync<Partners>, Repository<Partners>>()
                .RegisterType<IRepositoryAsync<PartnersContactedDetails>, Repository<PartnersContactedDetails>>()
                .RegisterType<IRepositoryAsync<MobileAppUpdatesModel>, Repository<MobileAppUpdatesModel>>()
                .RegisterType<IRepositoryAsync<UserUniformMeasurement>, Repository<UserUniformMeasurement>>()

                .RegisterType<IRepositoryAsync<OrganizationInfo>, Repository<OrganizationInfo>>()
                .RegisterType<IRepositoryAsync<OrgDesignation>, Repository<OrgDesignation>>()
                .RegisterType<IRepositoryAsync<OrganizationManagement>, Repository<OrganizationManagement>>()
                .RegisterType<IRepositoryAsync<OrganizationManagementDetail>, Repository<OrganizationManagementDetail>>()
                //raj
                .RegisterType<IRepositoryAsync<RecruitingCoach>, Repository<RecruitingCoach>>()
                .RegisterType<IRepositoryAsync<OrgSeasonTeam>, Repository<OrgSeasonTeam>>()
                .RegisterType<IRepositoryAsync<OrganizationCoach>, Repository<OrganizationCoach>>()

                .RegisterType<IRepositoryAsync<TeamType>, Repository<TeamType>>()
                .RegisterType<IRepositoryAsync<GoverningBody>, Repository<GoverningBody>>()
                .RegisterType<IRepositoryAsync<OrgSeason>, Repository<OrgSeason>>()
                .RegisterType<IRepositoryAsync<OrgTeam>, Repository<OrgTeam>>()
                .RegisterType<IRepositoryAsync<OrgInvitation>, Repository<OrgInvitation>>()
                .RegisterType<IRepositoryAsync<Division>, Repository<Division>>()
                .RegisterType<IRepositoryAsync<CoachRole>, Repository<CoachRole>>()
                .RegisterType<IRepositoryAsync<CoachSpeciality>, Repository<CoachSpeciality>>()
                .RegisterType<IRepositoryAsync<CoachWiseSpeciality>, Repository<CoachWiseSpeciality>>()
                .RegisterType<IRepositoryAsync<CoachTitleModel>, Repository<CoachTitleModel>>()

                .RegisterType<IRepositoryAsync<Survey>, Repository<Survey>>()
                .RegisterType<IRepositoryAsync<SurveyQuestion>, Repository<SurveyQuestion>>()
                .RegisterType<IRepositoryAsync<QuestionOption>, Repository<QuestionOption>>()
                .RegisterType<IRepositoryAsync<UserSurveyAns>, Repository<UserSurveyAns>>()
                .RegisterType<IRepositoryAsync<QuestionType>, Repository<QuestionType>>()

                .RegisterType<IRepositoryAsync<EmailAccount>, Repository<EmailAccount>>()
                .RegisterType<IRepositoryAsync<QueuedEmail>, Repository<QueuedEmail>>()
                .RegisterType<IRepositoryAsync<MessageTemplate>, Repository<MessageTemplate>>()
                .RegisterType<IRepositoryAsync<OrgEmailAccount>, Repository<OrgEmailAccount>>()
                .RegisterType<IRepositoryAsync<Notification>, Repository<Notification>>()
                .RegisterType<IRepositoryAsync<NoticeReceiver>, Repository<NoticeReceiver>>()
                .RegisterType<IRepositoryAsync<EmailUnsubscribed>, Repository<EmailUnsubscribed>>()
                .RegisterType<IRepositoryAsync<HelpContent>, Repository<HelpContent>>()

                .RegisterType<IRepositoryAsync<ActivitySubType>, Repository<ActivitySubType>>()
                .RegisterType<IRepositoryAsync<ActivityClassification>, Repository<ActivityClassification>>()
                .RegisterType<IRepositoryAsync<PBActivityType>, Repository<PBActivityType>>()
                .RegisterType<IRepositoryAsync<PBActivityCategory>, Repository<PBActivityCategory>>()
                .RegisterType<IRepositoryAsync<BodyParts>, Repository<BodyParts>>()
                .RegisterType<IRepositoryAsync<Intensity>, Repository<Intensity>>()
                .RegisterType<IRepositoryAsync<PBSkillLevel>, Repository<PBSkillLevel>>()
                .RegisterType<IRepositoryAsync<Equipments>, Repository<Equipments>>()
                .RegisterType<IRepositoryAsync<ActivityGroup>, Repository<ActivityGroup>>()
                .RegisterType<IRepositoryAsync<PBActivity>, Repository<PBActivity>>() //raj
                .RegisterType<IRepositoryAsync<PBTemplateCategory>, Repository<PBTemplateCategory>>()
                .RegisterType
                <IRepositoryAsync<PBTemplateCategoryActivityType>, Repository<PBTemplateCategoryActivityType>>()
                .RegisterType<IRepositoryAsync<PBActivityTypeCategory>, Repository<PBActivityTypeCategory>>()
                .RegisterType<IRepositoryAsync<ExternalLogin>, Repository<ExternalLogin>>()

                .RegisterType<IUserInfoService, UserInfoService>()
                .RegisterType<ICountryService, CountryService>()


                .RegisterType<IMemberStatusService, MemberStatusService>()
                .RegisterType<IAvailableStateService, AvailableStateService>()
                .RegisterType<IMemberTypeService, MemberTypeService>()
                .RegisterType<IMembershipTypeService, MembershipTypeService>()
                .RegisterType<IUserQuestionService, UserQuestionService>()
                .RegisterType<IUserQuestionAnsService, UserQuestionAnsService>()
                .RegisterType<IStateProvinceService, StateProvinceService>()
                .RegisterType<IPositionService, PositionService>()
                .RegisterType<IEthnicityService, EthnicityService>()
                .RegisterType<IEmailService, EmailHelper>()

                .RegisterType<IMeasurementMapService, MeasurementMapService>()
                .RegisterType<IMeasurementTypeService, MeasurementTypeService>()
                .RegisterType<IMeasurementUnitService, MeasurementUnitService>()
                .RegisterType<IBioCategoryService, BioCategoryService>()
                .RegisterType<IBioMeasurementService, BioMeasurementService>()
                .RegisterType<IBioMeasurementDetailsService, BioMeasurementDetailsService>()

                //.RegisterType<ISportsPositionService, SportsPositionService>()
                .RegisterType<ISportsTypeService, SportsTypeService>()
                .RegisterType<ISportsDominantPlaceService, SportsDominantPlaceService>()
                .RegisterType<IPlayerDominantSideService, PlayerDominantSideService>()
                .RegisterType<IPlayerSettingsService, PlayerSettingsService>()
                .RegisterType<IBhagService, BhagService>()
                .RegisterType<IBhagMilestoneService, BhagMilestoneService>()
                .RegisterType<IGoalService, GoalService>()
                .RegisterType<IKpmService, KpmService>()
                .RegisterType<IBiometricInformationService, BiometricInformationService>()
                .RegisterType<IUniformServices, UniformServices>()
                .RegisterType<IPlayerUniformMeasurementServices, PlayerUniformMeasurementServices>()
                .RegisterType<IPlayerSettingViewModelService, PlayerSettingViewModelService>()
                .RegisterType<IKpmViewModelService, KpmViewModelService>()
                .RegisterType<ISurveyService, SurveyService>()
                .RegisterType<ISurveyViewModelService, SurveyViewModelService>()
                .RegisterType<IOrganizationInfoService, OrganizationInfoService>()
                .RegisterType<IUserProfileService, UserProfileService>()
                .RegisterType<IUnverifiedPlayerService, UnverifiedPlayerService>()
                .RegisterType<IAddressService, AddressService>()
                .RegisterType<IVerifyTokenService, VerifyTokenService>()
                .RegisterType<ITaskService, TaskService>()
                .RegisterType<IEventTypeService, EventTypeService>()
                .RegisterType<IEventMetaReminderViewModelService, EventMetaReminderViewModelService>()
                .RegisterType<IPartnerService, PartnerService>()
                .RegisterType<IUserContactedPartnerService, UserContactedPartnerService>()
                 .RegisterType<IMobileAppUpdatesModelService, MobileAppUpdatesModelService>()
                 .RegisterType<ISeasonExpireReminderViewModelService, SeasonExpireReminderViewModelService>()

                .RegisterType<IQueuedEmailViewModelService, QueuedEmailViewModelService>()
                .RegisterType<ISchedulerViewModelService, SchedulerViewModelService>()
                .RegisterType<IProgramTypeService, ProgramTypeService>()
                .RegisterType<IAgeGroupService, AgeGroupService>()
                .RegisterType<ILicenseTypeService, LicenseTypeService>()
                .RegisterType<IEditionCategoryService, EditionCategoryService>()
                .RegisterType<IMembershipTypeService, MembershipTypeService>()
                .RegisterType<IEventTickerService, EventTickerService>()
                .RegisterType<IOrgBioSettingsService, OrgBioSettingsService>()
                .RegisterType<ITeamSkillLevelService, TeamSkillLevelService>()
                .RegisterType<IGuardianService, GuardianService>()
                .RegisterType<IUserLibraryService, UserLibraryService>()
                .RegisterType<IBracketLibraryService, BracketLibraryService>()
                .RegisterType<ILicenseService, LicenseService>()
                .RegisterType<IUserDocService, UserDocService>()
                .RegisterType<IDocumentTypeService, DocumentTypeService>()
                .RegisterType<IRelationService, RelationService>()
                .RegisterType<IFamilyInfoService, FamilyInfoService>()
                .RegisterType<IAcademicInfoService, AcademicInfoService>()
                .RegisterType<IPreviousTeamService, PreviousTeamService>()
                .RegisterType<IPlayerCollegeChoiceService, PlayerCollegeChoiceService>()
                .RegisterType<IUserAgentService, UserAgentService>()
                .RegisterType<IPlayLevelService, PlayLevelService>()
                .RegisterType<IPlayerPositionService, PlayerPositionService>()
                .RegisterType<IPlayerDraftService, PlayerDraftService>()
                .RegisterType<IHitterTypeService, HitterTypeService>()
                .RegisterType<IPlayerHitterTypeService, PlayerHitterTypeService>()
                .RegisterType<ICoachSportsInfoService, CoachSportsInfoService>()
                .RegisterType<IDocSharedWithService, DocSharedWithService>()
                .RegisterType<IPreviousPositionService, PreviousPositionService>()
                .RegisterType<IUserUnavailableNoteService, UserUnavailableNoteService>()
                .RegisterType<IAuthRefreshTokenService, AuthRefreshTokenService>()
                .RegisterType<IMobileDeviceService, MobileDeviceService>()
                .RegisterType<IPLayerImportService, PlayerImportService>() //raj
                .RegisterType<IDiscountService, DiscountService>() //raj
                .RegisterType<IOrganizationManagementService, OrganizationManagementService>()
                .RegisterType<IOrganizationManagementDetailService, OrganizationManagementDetailService>() //raj
                .RegisterType<IRecruitingCoachService, RecruitingCoachService>()
                .RegisterType<IOrgDesignationService, OrgDesignationService>()
                .RegisterType<ITeamTypeService, TeamTypeService>()
                .RegisterType<IGoverningBodyService, GoverningBodyService>()
                .RegisterType<IOrgSeasonService, OrgSeasonService>()
                .RegisterType<IOrgTeamService, OrgTeamService>()
                .RegisterType<IOrgSeasonTeamService, OrgSeasonTeamService>()
                .RegisterType<IOrgInvitationService, OrgInvitationService>()
                .RegisterType<IOrgPlayerService, OrgPlayerService>()
                .RegisterType<IOrgPlayerViewModelService, OrgPlayerViewModelService>()
                .RegisterType<IOrganizationCoachService, OrganizationCoachService>()
                .RegisterType<IDivisionService, DivisionService>()
                .RegisterType<ICoachRoleService, CoachRoleService>()
                .RegisterType<ICoachSpecialityService, CoachSpecialityService>()
                .RegisterType<ICoachWiseSpecialityService, CoachWiseSpecialityService>()
                .RegisterType<IEmailAccountService, EmailAccountService>()
                .RegisterType<IMessageTemplateService, MessageTemplateService>()
                .RegisterType<IOrgEmailAccountService, OrgEmailAccountService>()
                .RegisterType<IConfigManager, InMemoryConfigManager>()
                .RegisterType<IQueuedEmailService, QueuedEmailService>()
                .RegisterType<INotificationService, NotificationService>()
                .RegisterType<INotificationTemplateService, NotificationTemplateService>()
                .RegisterType<INotificationViewModelService, NotificationViewModelService>()
                .RegisterType<INoticeReceiverService, NoticeReceiverService>()
                .RegisterType<IEmailUnsubscribedService, EmailUnsubscribedService>()
                .RegisterType<IMessageService, MessageService>()
                .RegisterType<INotificationViewService, NotificationViewService<NotificationHub>>()
                .RegisterType<IInvitationNotifyViewService, InvitationNotifyViewService<InvitationHub>>()
                .RegisterType<ICommonNotificationViewService, CommonNotificationViewService<CommonHub>>()
                .RegisterType<IMessageNotifyViewService, MessageNotifyViewService<MessageHub>>()
                .RegisterType<IHelpService, HelpService>()
                .RegisterType<IActivitySubTypeService, ActivitySubTypeService>()
                .RegisterType<IActivityClassificationService, ActivityClassificationService>()
                .RegisterType<IPbActivityService, PbActivityService>() //raj
                .RegisterType<IPbActivityTypeService, PbActivityTypeService>()
                .RegisterType<IPbActivityCategoryService, PbActivityCategoryService>()
                .RegisterType<IBodyPartsService, BodyPartsService>()
                .RegisterType<IIntensityService, IntensityService>()
                .RegisterType<IPbSkillLevelService, PbSkillLevelService>()
                .RegisterType<IProgramBuilderService, ProgramBuilderService>()
                .RegisterType<IEquipmentsService, EquipmentsService>()
                .RegisterType<IActivityGroupService, ActivityGroupService>()
                .RegisterType<IPbTemplateCategoryService, PbTemplateCategoryService>()
                .RegisterType<IPbTemplateCategoryActivityTypeService, PbTemplateCategoryActivityTypeService>()
                .RegisterType<IPbActivityTypeCategoryService, PbActivityTypeCategoryService>()
                .RegisterType<IGameManagementService, GameManagementService>()
                .RegisterType<IReportService, ReportService>()
                .RegisterType<ISchedulerDeviceService, SchedulerDeviceService>()
                .RegisterType<IPlayerContractService, PlayerContractService>()
                .RegisterType<ICoachTitleService, CoachTitleService>()

                .RegisterType<ISurveyService, SurveyService>()
                .RegisterType<ISurveyQuestionService, SurveyQuestionService>()
                .RegisterType<IUserSurveyAnsService, UserSurveyAnsService>()
                .RegisterType<ISurveyQuestionTypeService, SurveyQuestionTypeService>()
                .RegisterType<ISurveyQuestionOptionService, SurveyQuestionOptionService>()
                .RegisterType<IOrgMembershipService, OrgMembershipService>()

                .RegisterType<ILocationService, LocationService>()
                .RegisterType<IPlayerRankingReportService, PlayerRankingReportService>()
                .RegisterType<IOrganizationService, OrganizationService>()
                .RegisterType<IBillPaymentService, BillPaymentService>()
                .RegisterType<IPaymentReportService, PaymentReportService>()

                .RegisterType<IStationService, StationService>()
                .RegisterType<IReservationService, ReservationService>()
                .RegisterType<ISportsService, SportsService>()
                .RegisterType<IModulePermissionService, ModulePermissionService>()
                .RegisterType<IOrgOccasionService, OrgOccasionService>()

                .RegisterType<ISettingServices, SettingServices>()
                .RegisterType<IExternalLoginService, ExternalLoginService>()
                 .RegisterType<IPPNPressRelease, PPNPressRelease>()
                 

                //View Model Services
                .RegisterType<IPaymentReportViewModelService, PaymentReportViewModelService>()
                .RegisterType<IFileUploadProvider, FileUploadProvider>()
                .RegisterType<IRecurrenceParseProvider, RecurrenceParseProvider>()
                .RegisterType<IPbActivityViewModelService, PbActivityViewModelService>()
                .RegisterType<IProgramBuilderViewModelService, ProgramBuilderViewModelService>()
                .RegisterType<IGameManagementViewModelService, GameManagementViewModelService>()
                .RegisterType<IReportViewModelService, ReportViewModelService>()
                .RegisterType<IEvaluationViewModelService, EvaluationViewModelService>()
                .RegisterType<ISchedulerDeviceViewModelService, SchedulerDeviceViewModelService>()
                .RegisterType<IPushNotificationViewModelService, PushNotificationViewModelService>()
                .RegisterType<IPlayerContractViewModelService, PlayerContractViewModelService>()
                .RegisterType<IGeneralFileViewModelService, GeneralFileViewModelService>()
                .RegisterType<IPushNotificationSender, PushNotificationSender>()
                .RegisterType<IGuardianViewModelService, GuardianViewModelService>()
                .RegisterType<IOrgPublicService, OrgPublicService>()
                .RegisterType<IUserLibraryViewModelService, UserLibraryViewModelService>()
                .RegisterType<IOrgPublicViewModelService, OrgPublicViewModelService>()
                .RegisterType<ILocationViewModelService, LocationViewModelService>()
                .RegisterType<IOrganizationViewModelService, OrganizationViewModelService>()
                .RegisterType<ILicenseViewModelService, LicenseViewModelService>()
                .RegisterType<IOrgGroupViewModelService, OrgGroupViewModelService>()
                .RegisterType<IOrgPaymentSettingViewModelService, OrgPaymentSettingViewModelService>()
                .RegisterType<IBillPaymentViewModelService, BillPaymentViewModelService>()
                .RegisterType<IDiscountViewModelService, DiscountViewModelService>()
                .RegisterType<IOrgMembershipViewModelService, OrgMembershipViewModelService>()
                .RegisterType<IStationViewModelService, StationViewModelService>()
                .RegisterType<IReservationViewModelService, ReservationViewModelService>()
                .RegisterType<IProfileViewModelService, ProfileViewModelService>()
                .RegisterType<IAutoPaymentViewModelService, AutoPaymentViewModelService>()
                .RegisterType<ICommonSystemAndJobService, CommonSystemAndJobService>()
                .RegisterType<IAddressServiceSp, AddressServiceSp>()
                .RegisterType<ICoachViewModelService, CoachViewModelService>()
                .RegisterType<ICoachCalendarService, CoachCalendarService>()
                .RegisterType<ISalesAgentViewModelService, SalesAgentViewModelService>()
                .RegisterType<ISalesAgentService, SalesAgentService>()
                .RegisterType<IOrgMembershipNotificationViewModelService, OrgMembershipNotificationViewModelService>()
                .RegisterType<ILicenseNotificationViewModelService, LicenseNotificationViewModelService>()
                .RegisterType<IEventNotificationViewModelService, EventNotificationViewModelService>()
                .RegisterType<IModulePermissionViewModelService, ModulePermissionViewModelService>()
                .RegisterType<IOrgOccasionViewModelService, OrgOccasionViewModelService>()
                .RegisterType<ISettingViewModelService, SettingViewModelService>()
                .RegisterType<IOrganizationUsesServices, OrganizationUsesServices>()
                .RegisterType<IAppReleaseNotificationByAdminViewModelService, AppReleaseNotificationByAdminViewModelService>()

                .RegisterType<IParentViewModelService, ParentViewModelService>()
                .RegisterType<IParentServices, ParentServices>()
                .RegisterType<IOrgLeaderBoardViewModelService, OrgLeaderBoardViewModelService>()
                .RegisterType<IOrgLeaderBoardService, OrgLeaderBoardService>()
                .RegisterType<IExternalLoginViewModelService, ExternalLoginViewModelService>();

            container.RegisterType<IChatService, ChatService>();
            container.RegisterType<IChatViewModelService, ChatViewModelService<ChatHub>>();

            container.RegisterType<IHitterHandicapService, HitterHandicapService>();
            container.RegisterType<IHitterHandicapViewModelService, HitterHandicapViewModelService>();


            container.RegisterType<PPNContext>(new PerResolveLifetimeManager());
            container.RegisterType<IQueuedEmailSpService, QueuedEmailSpService>();
            container.RegisterType<ICommonService, CommonService>();
        }
    }
}
