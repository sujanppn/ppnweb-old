using System;

namespace PPN.Web.Models
{
    public class ElmahLogModel
    {
        public string UserId { get; set; }
        public string ErrorMessage { get; set; }
    }

    public class OrganizationInfoModel
    {
        public string ProfilePhoto { get; set; }

        public string OrganizationName { get; set; }
        public string OrganizationCode { get; set; }
        public string PPNDomain { get; set; }
        public string EmailAddress { get; set; }
        public string TaxID { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string StreetNumber { get; set; }
        public string StreetAdderss { get; set; }
        public string Zip { get; set; }
        public string City { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public string PhoneNumber { get; set; }
        public int OrganizationId { get; set; }
        public string PrimaryColor { get; set; }
        public string SecondaryColor { get; set; }

        public int OrganizationTypeId { get; set; }
        public string OrganizationTypeName { get; set; }
        public string Website { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string TimeZone { get; set; }
        public string TimeZoneName { get; set; }
        public int ParentId { get; set; }
        public string ParentOrganizationName { get; set; }
        public string BrandImage { get; set; }
        public string EventImage { get; set; }
        public string OrgIntroduction { get; set; }
        public string OrgFooter { get; set; }
        //public string EventTitle { get; set; }
        //public string EventDescription { get; set; }

        //public bool? AllDayFlag { get; set; }
        //public DateTime? StartDateWithTimeZone { get; set; }
        //public DateTime? EndDateWithTimeZone { get; set; }
        //public string EventTimeZone { get; set; }
        //public string TimeZoneDisplayName { get; set; }
        //public string TimeZoneShortName { get; set; }
        //public string SeasonName { get; set; }
        //public string Location { get; set; }
        //public string LocationForMap { get; set; }


    }


    public class EventWithOrganizationInfoModel
    {
        public string ProfilePhoto { get; set; }
        public string OrganizationName { get; set; }
        public string EmailAddress { get; set; }
        public string TaxID { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string StreetNumber { get; set; }
        public string StreetAdderss { get; set; }
        public string Zip { get; set; }
        public string City { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public string PhoneNumber { get; set; }
        public int OrganizationId { get; set; }
        public string PrimaryColor { get; set; }
        public string SecondaryColor { get; set; }

        public int OrganizationTypeId { get; set; }
        public string OrganizationTypeName { get; set; }
        public string Website { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string TimeZone { get; set; }
        public string TimeZoneName { get; set; }
        public int ParentId { get; set; }
        public string ParentOrganizationName { get; set; }
        public string BrandImage { get; set; }
        public string EventImage { get; set; }
        public string EventDocument { get; set; }
        public string EventDocumentName { get; set; }
        public string OrgIntroduction { get; set; }
        public string OrgFooter { get; set; }
        public string EventTitle { get; set; }
        public string EventDescription { get; set; }

        public bool AllDayFlag { get; set; }
        public DateTime StartDateWithTimeZone { get; set; }
        public DateTime EndDateWithTimeZone { get; set; }
        public string EventTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string TimeZoneShortName { get; set; }
        public string SeasonName { get; set; }
        public string Location { get; set; }
        public string LocationForMap { get; set; }


    }
}