using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.User
{
    public class UserUnavailableInputGetModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("TimeZoneIdentifier")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string TimeZoneIdentifier { get; set; }

    }
    public class UserUnavailableModel
    {
        public int? UserUnavailableId { get; set; }
        public Int16? AvailableId { get; set; }
        public string AvailState { get; set; }
        public string AvailStateLookupName { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public string Remarks { get; set; }
        public int? InjuryStatusId { get; set; }
        public string InjuryStatusName { get; set; }
        public string InjuredStatusColor { get; set; }
        public int? InjuryTypeId { get; set; }
        public string InjuryTypeName { get; set; }

    }

    

    public class CoachPublicProfile
    {

        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }

        //public int EditionCategoryId { get; set; }
        public string UserType { get; set; }
        public string Gender { get; set; }
        public string BirthDate { get; set; }
        public int AvailableId { get; set; }
        public string AvailState { get; set; }
        public string UserProfileImage { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string City { get; set; }
        public string ZipCode { get; set; }
        public string StateName { get; set; }
        public int? StateId { get; set; }
        public string CountryName { get; set; }
        public int? CountryId { get; set; }
        public int Height { get; set; }
        public decimal Weight { get; set; }
        public int WeightUnitId { get; set; }
        public string WeightUnitName { get; set; }
        public string WeightUnitShortName { get; set; }
        public string SeasonTeamNames { get; set; }
        public string Biography { get; set; }
        [NotMapped]
        public object UserAbsence { get; set; }
        [NotMapped]
        public string AvailableState { get; set; }
        [NotMapped]
        public string UnAvailabilityNote { get; set; }
        public int HeightFeet { get; set; }
        public int Age { get; set; }
        public int HeightInch { get; set; }
        public int? SportsId { get; set; }
        public int? EthnicityId { get; set; }
        public string CoachTitle { get; set; }
        public string SportsName { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationLogo { get; set; }
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        public string RoleNameLookup { get; set; }
        public string RoleName { get; set; }
        public UserUnavailableModel UserUnavailable { get; set; }
        public int? DailyCalorieTarget { get; set; }
    }

    public class PlayerPublicProfileGetInputModel
    {
        
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("SportId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootUrl { get; set; }

    }
    public class PlayerPublicProfile
    {
        public string FullName { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public string UserName { get; set; }
        public bool? DontSendEmail { get; set; }
        public bool? EmailVerified { get; set; }

        //public int EditionCategoryId { get; set; }
        public string UserType { get; set; }
        public string Gender { get; set; }
        public string BirthDate { get; set; }
        public int AvailableId { get; set; }
        public string AvailState { get; set; }
        public string UserProfileImage { get; set; }
        public Int16? GraduationYear { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string City { get; set; }
        public string ZipCode { get; set; }
        public string StateName { get; set; }
        public int? StateId { get; set; }
        public string CountryName { get; set; }
        public int? CountryId { get; set; }
        public int? Height { get; set; }
        public int? Inch { get; set; }
        public decimal? Weight { get; set; }
        public int? WeightUnitId { get; set; }
        public string WeightUnitName { get; set; }
        public string WeightUnitShortName { get; set; }
        public string SeasonTeamNames { get; set; }
        public string Biography { get; set; }
        [NotMapped]
        private object _dominantPlaceList;
        public object DominantPlaceList
        {
            get
            {
                return _dominantPlaceList == null ? null : JsonConvert.DeserializeObject(_dominantPlaceList.ToString());
            }
            set
            {
                _dominantPlaceList = value;
            }
        }
        [NotMapped]
        public object UserAbsence { get; set; }
        [NotMapped]
        public string AvailableState { get; set; }
        [NotMapped]
        public string UnAvailabilityNote { get; set; }
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public int Age { get; set; }
        public bool HasProfileVideoPath { get; set; }
        public bool? IsAdmin { get; set; }
        //public string ParentEmail1 { get; set; }
        //public string ParentEmail2 { get; set; }
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        public int DailyCalorieTarget { get; set; }
        public int? SportsId { get; set; }
        public string SportsName { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationLogo { get; set; }
        public int? EthnicityId { get; set; }
        public string JerseyNumber { get; set; }
        public string FirstPreferredPosition { get; set; }
        public string PreferredPosition { get; set; }
        public string PrimaryPosition { get; set; }
        public string SecondaryPosition { get; set; }
        public string ProfileVideoURL { get; set; }

        public List<GuardianModel> Guardian { get; set; }
        public bool? AllowEditPlayerProfile { get; set; }
        public UserUnavailableModel UserUnavailable { get; set; }
        public bool? IsPaidMember { get; set; }

        public bool? HasCreditCard { get; set; }
        public string NCAANumber { get; set; }
        public string FacebookURL { get; set; }
        public string InstagramURL { get; set; }
        public string TwitterURL { get; set; }
        public string LacrosseNumber { get; set; }
        public bool? ShowEvaluation { get; set; }
    }

    public class UserBasicInfo
    {
        public string FullName { get; set; }
        public string UserEmail { get; set; }
        public string UserPhone { get; set; }
        public string UserType { get; set; }
        public bool? DontSendEmail { get; set; }

    }

    public class GuardianModel
    {
        public int GuardianId { get; set; }
        public string GuardianName { get; set; }
        public string GuardianEmail { get; set; }
        public bool? ReceiveNotification { get; set; }
        public int? RelationId { get; set; }
        public int UserId { get; set; }
        public string Relation { get; set; }
    }

    public class CoachPerformanceCenterStatModel
    {
        public int ActiveUserCnt { get; set; }
        public int TeamCnt { get; set; }
        public int EventCompletedCnt { get; set; }
        public int SurveyCompletedUserCnt { get; set; }
        public int ReleasedUserCnt { get; set; }
        public int NewUserCnt { get; set; }
        public decimal? SurveyCompliance { get; set; }
        public decimal? ProgramCompliance { get; set; }
        public int EventCancelledCnt { get; set; }
    }

    public class ProfileWeightageResult
    {
        public string DisplayName { get; set; }
        public string LookupName { get; set; }
        public int Percent { get; set; }
        public int CompletedPercent { get; set; }
    }

    public class ProfileCompletionResult
    {
        public int TotalCompletedPercent { get; set; }
    }

    public class ProfileCompletionReport
    {
        public List<ProfileWeightageResult> ProfileWeightageResult { get; set; }
        public ProfileCompletionResult ProfileCompletionResult { get; set; }
    }
}
