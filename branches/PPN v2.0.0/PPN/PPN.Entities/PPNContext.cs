using System.Collections.Generic;
using System.Data.Entity;
using System.Data.SqlClient;
using CodeFirstStoredProcs;
using PPN.Entities.Mapping;
using PPN.Entities.Mapping.Coach;
using PPN.Entities.Mapping.Help;
using PPN.Entities.Mapping.Lookups;
using PPN.Entities.Mapping.Measurement;
using PPN.Entities.Mapping.Notification;
using PPN.Entities.Mapping.Organization;
using PPN.Entities.Mapping.Partner;
using PPN.Entities.Mapping.ProgramBuilder;
using PPN.Entities.Mapping.Scheduler;
using PPN.Entities.Mapping.Sports;
using PPN.Entities.Mapping.User;
using PPN.Entities.Models;
using PPN.Entities.Models.Coach;
using PPN.Entities.Models.Help;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Measurement;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.Partner;
using PPN.Entities.Models.ProgramBuilder;
using PPN.Entities.Models.Scheduler;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.Survey;
using PPN.Entities.Models.User;
using Repository.Pattern.Ef6;
using BioMeasurementMap = PPN.Entities.Mapping.User.BioMeasurementMap;

namespace PPN.Entities
{

    public partial class PPNContextSp : DataContext
    {
        static PPNContextSp()
        {
            Database.SetInitializer<PPNContextSp>(null);
        }
        public PPNContextSp(): base("Name=PPNContext")
        {
        }
    }
    public class PPNContext : DataContext
    {
        static PPNContext()
        {
            Database.SetInitializer<PPNContext>(null);
        }

        public PPNContext(): base("Name=PPNContext")
        {
            // this.Configuration.AutoDetectChangesEnabled = false;
            Configuration.LazyLoadingEnabled = true;
        }
        public void DisableAutoDetect()
        {
            Configuration.AutoDetectChangesEnabled = false;
        }
        public void EnableAutoDetect()
        {
            Configuration.AutoDetectChangesEnabled = true;
        }

        public ResultsList ExecSp<T>(StoredProc<T> procedure, T data)
        {
            return this.CallStoredProc<T>(procedure, data);
        }

        public ResultsList ExecSp(StoredProc procedure, int? commandTimeout, IEnumerable<SqlParameter> parms = null)
        {
            return this.CallStoredProc(procedure, commandTimeout, parms);
        }

        public ResultsList ExecSp(StoredProc procedure, IEnumerable<SqlParameter> parms = null)
        {
            return this.CallStoredProc(procedure, parms);
        }

        public ResultsList ExecSp<T>(StoredProc<T> procedure, int? commandTimeout, T data)
        {
            return this.CallStoredProc(procedure, commandTimeout, data);
        }
        #region User
        public DbSet<UserInfo> UserInfo { get; set; }
        public DbSet<UnverifiedPlayer> UnverifiedPlayer { get; set; }
        public DbSet<ExternalLogin> ExternalLogin { get; set; }
        public DbSet<UserDoc> UserDoc { get; set; }
        public DbSet<UserQuestion> UserQuestion { get; set; }
        public DbSet<UserQuestionAns> UserQuestionAns { get; set; }
        public DbSet<UserProfile> UserProfile { get; set; }
        public DbSet<MemberStatus> MemberStatus { get; set; }
        public DbSet<FamilyInfo> FamilyInfo { get; set; }
        public DbSet<AcademicInfo> AcademicInfo { get; set; }
        public DbSet<PreviousTeam> PreviousTeam { get; set; }
        public DbSet<PlayerCollegeChoice> PlayerCollegeChoice { get; set; }
        public DbSet<UserAgent> UserAgent { get; set; }
        public DbSet<PlayerPosition> PlayerPosition { get; set; }
        public DbSet<PlayerDraft> PlayerDraft { get; set; }
        public DbSet<PlayerHitterType> PlayerHitterType { get; set; }
        public DbSet<CoachSportsInfo> CoachSportsInfo { get; set; }
        public DbSet<DocSharedWith> DocSharedWith { get; set; }
        public DbSet<PreviousPosition> PreviousPosition { get; set; }
        public DbSet<UserUnavailableNote> UserUnavailableNote { get; set; }
        public DbSet<AuthRefreshToken> AuthRefreshToken { get; set; }
        public DbSet<Bhag> Bhag { get; set; }
        public DbSet<BioCategory> BioCategory { get; set; }
        public DbSet<BhagMilestone> BhagMilestone { get; set; }
        public DbSet<BiometricInformation> BiometricInformation { get; set; }
        public DbSet<Uniforms> Uniforms { get; set; }
        public DbSet<Partners> Partners { get; set; }
        public DbSet<PartnersContactedDetails> PartnersContactedDetails { get; set; }
        public DbSet<MobileAppUpdatesModel> MobileAppUpdates { get; set; }
        public DbSet<BioMeasurement> BioMeasurement { get; set; }
        public DbSet<BioMeasurementDetails> BioMeasurementDetails { get; set; }
        public DbSet<UserUniformMeasurement> PlayerUniformMeasurement { get; set; }

        public DbSet<PushNotification> PushNotification { get; set; }
        public DbSet<MobileDevice> MobileDevice { get; set; }
        public DbSet<Guardian> Guardian { get; set; }
        public DbSet<UserLibrary> UserLibrary { get; set; }
        public DbSet<BracketLibrary> BracketLibrary { get; set; }
        public DbSet<PlayerImport> PlayerImport { get; set; } //playerimport table extract

        
        #endregion
        #region LookUp
        public DbSet<Country> Country { get; set; }
        public DbSet<StateProvince> StateProvince { get; set; }
        public DbSet<MemberType> MemberType { get; set; }
        public DbSet<MembershipType> MembershipTyp { get; set; }
        public DbSet<MeasurementMap> MeasurementMap { get; set; }
        public DbSet<MeasurementType> MeasurementType { get; set; }
        public DbSet<MeasurementUnit> MeasurementUnit { get; set; }
        public DbSet<Ethnicity> Ethnicity { get; set; }
        public DbSet<Position> Position { get; set; }
        public DbSet<AgeGroup> AgeGroup { get; set; }
        public DbSet<LicenseType> LicenseType { get; set; }
        public DbSet<EditionCategory> EditionCategory { get; set; }
        public DbSet<DocumentType> DocumentType { get; set; }
        public DbSet<Relation> Relation { get; set; }
        public DbSet<PlayLevel> PlayLevel { get; set; }
        public DbSet<AvailableState> AvailableState { get; set; }
        public DbSet<TeamType> TeamType { get; set; }
        public DbSet<GoverningBody> GoverningBodies { get; set; }
        public DbSet<Division> Division { get; set; }
        public DbSet<HitterType> HitterType { get; set; }
        public DbSet<TeamSkillLevel> TeamSkillLevel { get; set; }

        #endregion LookUp
        #region Sports
        public DbSet<SportsType> SportsType { get; set; }
      
        public DbSet<SportsDominantPlace> SportsDominantPlace { get; set; }
        public DbSet<PlayerDominantSide> PlayerDominantSide { get; set; }
        #endregion
        #region Organization
        public DbSet<OrganizationInfo> OrganizationInfo { get; set; }
        
        public DbSet<OrganizationManagement> OrganizationHierarchy { get; set; }
        public DbSet<OrgDesignation> OrgDesignation { get; set; }
        public DbSet<OrgSeason> OrgSeasons { get; set; }
        public DbSet<OrgTeam> OrgTeams { get; set; }
        public DbSet<OrgSeasonTeam> OrgSeasonTeams { get; set; }
        public DbSet<OrgInvitation> OrgInvitation { get; set; }
        public DbSet<OrganizationCoach> OrganizationCoach { get; set; }
        public DbSet<OrganizationManagementDetail> OrganizationManagementDetail { get; set; }
        public DbSet<RecruitingCoach> RecruitingCoach { get; set; }
        public DbSet<OrgEmailAccount> OrgEmailAccount { get; set; }
        #endregion
        #region Scheduler
        public DbSet<EventModel> Task { get; set; }
        public DbSet<EventType> EventType { get; set; }
        public DbSet<ProgramType> ProgramType { get; set; }
        #endregion
        #region Notification
        public DbSet<EmailAccount> EmailAccount { get; set; }
        public DbSet<QueuedEmail> QueuedEmail { get; set; }
        public DbSet<MessageTemplate> MessageTemplate { get; set; }
        public DbSet<Notification> Notification { get; set; }
        public DbSet<NoticeReceiver> NoticeReceiver { get; set; }
        public DbSet<EmailUnsubscribed> EmailUnsubscribed { get; set; }
        #endregion
        #region Coach
        public DbSet<CoachRole> CoachRole { get; set; }
        public DbSet<CoachSpeciality> CoachSpeciality { get; set; }
        public DbSet<CoachWiseSpeciality> CoachWiseSpeciality { get; set; }

        public DbSet<CoachTitleModel> CoachTitle { get; set; }
        #endregion
        #region ProgramBuilder
        public DbSet<ActivitySubType> ActivitySubType { get; set; }
        public DbSet<ActivityClassification> ActivityClassification { get; set; }
        public DbSet<PBActivityType> PBActivityType { get; set; }
        public DbSet<PBActivityCategory> PBActivityCategory { get; set; }
        public DbSet<BodyParts> BodyParts { get; set; }
        public DbSet<Intensity> Intensity { get; set; }
        public DbSet<PBSkillLevel> PBSkillLevel { get; set; }
        public DbSet<Equipments> Equipments { get; set; }
        public DbSet<ActivityGroup> ActivityGroup { get; set; }
        public DbSet<PBTemplateCategory> PBTemplateCategory { get; set; }
        public DbSet<PBTemplateCategoryActivityType> PBTemplateCategoryActivityType { get; set; }
        public DbSet<PBActivityTypeCategory> PBActivityTypeCategory { get; set; }

        public DbSet<PBActivity> PBActivity { get; set; } //raj
        
        #endregion
        public DbSet<Address> Address { get; set; }
        public DbSet<VerifyToken> VerifyToken { get; set; }
        public DbSet<HelpContent> HelpContent { get; set; }
        #region Survey
        public DbSet<Survey> Survey { get; set; }
        public DbSet<SurveyQuestion> SurveyQuestion { get; set; }
        public DbSet<UserSurveyAns> UserSurveyAns { get; set; }
        public DbSet<QuestionType> QuestionType { get; set; }
        public DbSet<QuestionOption> QuestionOption { get; set; }
        #endregion

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            #region Lookup
            modelBuilder.Configurations.Add(new CountryMap());
            modelBuilder.Configurations.Add(new StateProvinceMap());
            modelBuilder.Configurations.Add(new MemberTypeMap());
            modelBuilder.Configurations.Add(new MembershipTypeMap());
            modelBuilder.Configurations.Add(new MeasurementMapMap());
            modelBuilder.Configurations.Add(new MeasurementTypeMap());
            modelBuilder.Configurations.Add(new MeasurementUnitMap());
            modelBuilder.Configurations.Add(new EthnicityMap());
            modelBuilder.Configurations.Add(new PositionMap());

            modelBuilder.Configurations.Add(new MemberStatusMap());
            modelBuilder.Configurations.Add(new AgeGroupMap());
            modelBuilder.Configurations.Add(new LicenseTypeMap());
            modelBuilder.Configurations.Add(new EditionCategoryMap());
            modelBuilder.Configurations.Add(new DocumentTypeMap());
            modelBuilder.Configurations.Add(new RelationMap());
            modelBuilder.Configurations.Add(new PlayLevelMap());
            modelBuilder.Configurations.Add(new AvailableStateMap());
            modelBuilder.Configurations.Add(new TeamTypeMap());
            modelBuilder.Configurations.Add(new GoverningBodyMap());
            modelBuilder.Configurations.Add(new DivisionMap());
            modelBuilder.Configurations.Add(new HitterTypeMap());
            modelBuilder.Configurations.Add(new TeamSkillLevelMap());

            #endregion
            #region Sports
            modelBuilder.Configurations.Add(new SportsTypeMap());
            modelBuilder.Configurations.Add(new SportsDominantPlaceMap());
            modelBuilder.Configurations.Add(new PlayerDominantSideMap());
            #endregion
            #region User

            modelBuilder.Configurations.Add(new UnverifiedPlayerMap());
            modelBuilder.Configurations.Add(new UserInfoMap());
            modelBuilder.Configurations.Add(new UserQuestionMap());
            modelBuilder.Configurations.Add(new UserQuestionAnsMap());
            modelBuilder.Configurations.Add(new UserProfileMap());
            modelBuilder.Configurations.Add(new ExternalLoginMap());

            modelBuilder.Configurations.Add(new UserDocMap());
            modelBuilder.Configurations.Add(new FamilyInfoMap());
            modelBuilder.Configurations.Add(new AcademicInfoMap());
            modelBuilder.Configurations.Add(new PreviousTeamMap());
            modelBuilder.Configurations.Add(new PlayerCollegeChoiceMap());
            modelBuilder.Configurations.Add(new UserAgentMap());
            modelBuilder.Configurations.Add(new PlayerPositionMap());
            modelBuilder.Configurations.Add(new PlayerDraftMap());
            modelBuilder.Configurations.Add(new PlayerHitterTypeMap());
            modelBuilder.Configurations.Add(new CoachSportsInfoMap());
            modelBuilder.Configurations.Add(new DocSharedWithMap());
            modelBuilder.Configurations.Add(new PreviousPositionMap());
            modelBuilder.Configurations.Add(new UserUnavailableNoteMap());
            modelBuilder.Configurations.Add(new AuthRefreshTokenMap());
            modelBuilder.Configurations.Add(new BhagMap());
            modelBuilder.Configurations.Add(new BhagMilestoneMap());
            modelBuilder.Configurations.Add(new BiometricInformationMap());
            modelBuilder.Configurations.Add(new UniformsMap());
            modelBuilder.Configurations.Add(new UserUniformMeasurementMap());
            modelBuilder.Configurations.Add(new BioMeasurementMap());
            modelBuilder.Configurations.Add(new BioMeasurementDetailsMap());
            modelBuilder.Configurations.Add(new BioCategoryMap());
            modelBuilder.Configurations.Add(new MobileDeviceMap());
            modelBuilder.Configurations.Add(new GuardianMap());
            modelBuilder.Configurations.Add(new UserLibraryMap());
            modelBuilder.Configurations.Add(new BracketLibraryMap());
            modelBuilder.Configurations.Add(new PlayerImportMap());
            modelBuilder.Configurations.Add(new PartnersMap());
            modelBuilder.Configurations.Add(new PartnersContactedDetailsMap());
            modelBuilder.Configurations.Add(new MobileAppUpdatesModelMap());

            #endregion
            #region Organization
            modelBuilder.Configurations.Add(new OrganizationInfoMap());
            modelBuilder.Configurations.Add(new OrganizationManagementMap());
            modelBuilder.Configurations.Add(new OrgDesignationMap());
            modelBuilder.Configurations.Add(new OrgSeasonMap());
            modelBuilder.Configurations.Add(new OrgTeamMap());
            modelBuilder.Configurations.Add(new OrgSeasonTeamMap());//OrgSeasonTeam
            modelBuilder.Configurations.Add(new OrgInvitationMap());
            modelBuilder.Configurations.Add(new OrganizationCoachMap());
            modelBuilder.Configurations.Add(new OrganizationManagementDetailMap());//raj
            modelBuilder.Configurations.Add(new RecruitingCoachMap());
            modelBuilder.Configurations.Add(new OrgEmailAccountMap());
            #endregion
            #region Scheduler
            modelBuilder.Configurations.Add(new TaskMap());
            modelBuilder.Configurations.Add(new EventTypeMap());
            modelBuilder.Configurations.Add(new ProgramTypeMap());
            #endregion
            modelBuilder.Configurations.Add(new AddressMap());
            modelBuilder.Configurations.Add(new VerifyTokenMap());
            #region Coach
            modelBuilder.Configurations.Add(new CoachRoleMap());
            modelBuilder.Configurations.Add(new CoachSpecialityMap());
            modelBuilder.Configurations.Add(new CoachWiseSpecialityMap());
            modelBuilder.Configurations.Add(new CoachTitleMap());
            #endregion
            #region Notification
            modelBuilder.Configurations.Add(new EmailAccountMap());
            modelBuilder.Configurations.Add(new QueuedEmailMap());
            modelBuilder.Configurations.Add(new MessageTemplateMap());
            modelBuilder.Configurations.Add(new NotificationMap());
            modelBuilder.Configurations.Add(new NoticeReceiverMap());
            modelBuilder.Configurations.Add(new EmailUnsubscribedMap());
            #endregion
            modelBuilder.Configurations.Add(new HelpMap());
            #region ProgramBuilder
            modelBuilder.Configurations.Add(new ActivitySubTypeMap());
            modelBuilder.Configurations.Add(new ActivityClassificationMap());
            modelBuilder.Configurations.Add(new PBActivityTypeMap());
            modelBuilder.Configurations.Add(new PBActivityCategoryMap());
            modelBuilder.Configurations.Add(new BodyPartsMap());
            modelBuilder.Configurations.Add(new IntensityMap());
            modelBuilder.Configurations.Add(new PBSkillLevelMap());
            modelBuilder.Configurations.Add(new EquipmentsMap());
            modelBuilder.Configurations.Add(new ActivityGroupMap());
            modelBuilder.Configurations.Add(new PBActivityMap());//raj
            modelBuilder.Configurations.Add(new PBTemplateCategoryMap());
            modelBuilder.Configurations.Add(new PBTemplateCategoryActivityTypeMap());
            modelBuilder.Configurations.Add(new PBActivityTypeCategoryMap());
            #endregion
            #region Survey
            modelBuilder.Configurations.Add(new SurveyMap());
            modelBuilder.Configurations.Add(new SurveyQuestionMap());
            modelBuilder.Configurations.Add(new QuestionTypeMap());
            modelBuilder.Configurations.Add(new QuestionOptionMap());
            #endregion
        }

    }


}