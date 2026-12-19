using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using System.Data;
using System.ComponentModel.DataAnnotations;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Reservation
{
    public class TimeZoneFormatter {
        public static string GetUtcTime(DateTime dt, string timeZone)
        {
            TimeZoneInfo timeInfo = TimeZoneInfo.FindSystemTimeZoneById(timeZone);
            DateTime userTime = TimeZoneInfo.ConvertTimeFromUtc(dt, timeInfo);
            return userTime.ToString("hh:mm tt");
        }
    }
    public class StationListDisplayModel
    {
        private string _openingHour;
        private string _closingHour;
        public Int64 StationId { get; set; }
        public string StationName { get; set; }
        public string Location { get; set; }
        public string StationTimeZone { get; set; }
        public string OpeningHour
        {
            get
            {
                return !string.IsNullOrEmpty(_openingHour) ? DateTime.Parse(_openingHour).ToString("hh:mm tt") : "";
                //return DateTime.Parse(_openingHour).ToString("hh:mm tt");
            }
            set { _openingHour = value; }
        }
        public string ClosingHour
        {
            get
            {
                return !string.IsNullOrEmpty(_closingHour) ? DateTime.Parse(_closingHour).ToString("hh:mm tt") : "";
            }
            set { _closingHour = value; }
        }
        public bool IsActive { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public string Thumbnail { get; set; }
        public int StationTypeId { get; set; }
        public string StationTypeName { get; set; }
        public string TimezoneShortName { get; set; }
    }
    public class StationDetailDisplayModel
    {
        private string _openingHour;
        private string _closingHour;
        public Int64 StationId { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string StationName { get; set; }
        public int StationTypeId { get; set; }
        public string StationType { get; set; }
        public Int64 LocationId { get; set; }
        public string Location { get; set; }
        public string OpeningHour
        {
            get
            {
                return !string.IsNullOrEmpty(_openingHour) ? DateTime.Parse(_openingHour).ToString("hh:mm tt") : "";
            }
            set { _openingHour = value; }
        }
        public string ClosingHour
        {
            get
            {
                return !string.IsNullOrEmpty(_closingHour) ? DateTime.Parse(_closingHour).ToString("hh:mm tt") : "";
            }
            set { _closingHour = value; }
        }
        public bool IsActive { get; set; }
        public decimal FeePerThirtyMinutes { get; set; }
        public string ImagePath { get; set; }
        public string ThumbnailPath { get; set; }
        public string Description { get; set; }
        public string StationTimeZone { get; set; }
        public bool? IsPublic { get; set; }
    }
    public class StationSaveInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("StationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public Int64 StationId { get; set; }

        [StoredProcAttributes.Name("StationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string StationName { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64? LocationId { get; set; }

        [StoredProcAttributes.Name("OpeningHour")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Time)]
        public TimeSpan OpeningHour { get; set; }

        [StoredProcAttributes.Name("ClosingHour")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Time)]
        public TimeSpan ClosingHour { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string StationTimeZone { get; set; }

        [StoredProcAttributes.Name("StationTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? StationTypeId { get; set; }

        [StoredProcAttributes.Name("FeePerThirtyMinutes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal FeePerThirtyMinutes { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("ImagePath")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ImagePath { get; set; }

        [StoredProcAttributes.Name("ThumbnailPath")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ThumbnailPath { get; set; }

        [StoredProcAttributes.Name("StationImageRemove")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public bool StationImageRemove { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsPublic")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsPublic { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public long ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public class StationListDisplayModelPagination : PaginationModel
    {
        public List<StationListDisplayModel> Stations { get; set; }
        public Pagination Pagination { get; set; }
    }
    public class StationParamModel {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64 LocationId { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool ShowDeleted { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Page { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("Field")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Field { get; set; }

        [StoredProcAttributes.Name("Dir")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Dir { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RootUrl { get; set; }

        [StoredProcAttributes.Name("IsPublic")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsPublic { get; set; }
    }
}
