using System;
using System.Collections.Generic;
using System.Linq;
using CodeFirstStoredProcs;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.ComponentModel.DataAnnotations;


namespace PPN.Entities.StoredProcedures.Models.Scheduler
{
    class Location
    {
    }

    public class LocationModel
    {
        private string _openingHour;
        private string _closingHour;
        public long LocationId { get; set; }
        public long OrganizationId { get; set; }
              
        public string LocationName { get; set; }
        //public decimal Latitude { get; set; }
        //public decimal Longitude { get; set; }
        public string Notes { get; set; }
        //public string Links { get; set; }
             
        public string Url { get; set; }      
        public string Street1 { get; set; }               
        public string Street2 { get; set; }      
        public string City { get; set; }
        public int StateId { get; set; }
        public string StateName { get; set; }
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public string ZipCode { get; set; }
        public string TimeZone { get; set; }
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
        public string DisplayLocationName { get; set; }
        public bool? AllowStation { get; set; }
        public bool? HasStation { get; set; }
        public int StationCount { get; set; }
        public decimal? FeePerThirtyMinutes { get; set; }
        public decimal? FeePerDay { get; set; }

    }

    public class LocationSaveInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        
        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public long LocationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public long OrganizationId { get; set; }
                
        [StoredProcAttributes.Name("LocationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LocationName { get; set; }

        //[StoredProcAttributes.Name("Latitude")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public decimal Latitude { get; set; }

        //[StoredProcAttributes.Name("Longitude")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public decimal Longitude { get; set; }

        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Notes { get; set; }


        //[StoredProcAttributes.Name("Links")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string Links { get; set; }


        [StoredProcAttributes.Name("Url")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Url { get; set; }

        [StoredProcAttributes.Name("Street1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Street1 { get; set; }

        [StoredProcAttributes.Name("Street2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Street2 { get; set; }

        [StoredProcAttributes.Name("City")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string City { get; set; }

        [StoredProcAttributes.Name("StateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? StateId { get; set; }

        [StoredProcAttributes.Name("CountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CountryId { get; set; }

        [StoredProcAttributes.Name("ZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ZipCode { get; set; }

        #region For Station Manipulation

        [StoredProcAttributes.Name("AllowStation")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? AllowStation { get; set; }

        [StoredProcAttributes.Name("FeePerThirtyMinutes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? FeePerThirtyMinutes { get; set; }

        [StoredProcAttributes.Name("FeePerDay")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? FeePerDay { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TimeZone { get; set; }
        [StoredProcAttributes.Name("OpeningHour")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Time)]
        public TimeSpan OpeningHour { get; set; }
        [StoredProcAttributes.Name("ClosingHour")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Time)]
        public TimeSpan ClosingHour { get; set; }

        #endregion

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

    public class LocationDeleteModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("LocationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public long LocationId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public long OrganizationId { get; set; }

        [StoredProcAttributes.Name("LocationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string LocationName { get; set; }

        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Notes { get; set; }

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

    public class OrgEventLocationList
    {
        public Int64 LocationId { get; set; }
        public string LocationName { get; set; }
        public string DisplayName { get; set; }
        public string City { get; set; }
        public string StateName { get; set; }
        public string OrganizationName { get; set; }
        public bool HasStation { get; set; }
    }
}
