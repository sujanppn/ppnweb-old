using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.ComponentModel.DataAnnotations.Schema;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.Kpm
{
    public class KpmGetInputModel
    {
        [StoredProcAttributes.Name("KpmId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KpmId { get; set; }

        [StoredProcAttributes.Name("KpmName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string KpmName { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }


        [StoredProcAttributes.Name("OwnerUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerUserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("KpmTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmTypeId { get; set; }

        [StoredProcAttributes.Name("KpmSubTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmSubTypeId { get; set; }

        [StoredProcAttributes.Name("KpmOf")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmOf { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Binary)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public class OrgKpmGetInputModel
    {
        [StoredProcAttributes.Name("KpmId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KpmId { get; set; }
        
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        
    }

    public class OrgKpmGetListInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }       

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }
    }

    public class OrgKpmGetPlayersInputModel
    {
        [StoredProcAttributes.Name("KpmId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KpmId { get; set; }

        [StoredProcAttributes.Name("RootUrl")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowAll { get; set; }

    }

    public class KpmModel
    {
        public int KpmId { get; set; }
        public string KpmName { get; set; }
        public string KpmTypeLookUpName { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int? OwnerUserId { get; set; }
        public int? SportsId { get; set; }
        public int? KpmTypeId { get; set; }
        public string KpmTypeName { get; set; }
        public int? KpmSubTypeId { get; set; }
        public string KpmSubTypeName { get; set; }
        public int KpmOf { get; set; }
        public string KpmOfName { get; set; }
        public bool IsActive { get; set; }        
    }

    public class OrgKpmModel
    {
        public int KpmId { get; set; }
        public string KpmName { get; set; }
        public string KpmTypeLookUpName { get; set; }
        public int? KpmTypeId { get; set; }
        public string KpmTypeName { get; set; }
        public int? KpmSubTypeId { get; set; }
        public string KpmSubTypeName { get; set; }
        public int KpmOf { get; set; }
        public string KpmOfName { get; set; }
        public string AssignedPlayer { get; set; }
    }

    public class OrgKpmInviteeModel
    {
        public string InviteeType { get; set; }
        public int InviteeCode { get; set; }
        public string FullName { get; set; }
    }

    public class OrgAssignedKpmModel
    {
        public int KpmId { get; set; }
        public string KpmName { get; set; }
        public string KpmTypeName { get; set; }
        public string LookUpName { get; set; }
    }

    public class OrgKpmPagination : PaginationModel
    {
        public List<OrgKpmModel> Kpm { get; set; }
    }

    public class KpmPagination : PaginationModel
    {
        public List<KpmModel> Kpm { get; set; }
    }

    public class KpmUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("KpmId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KpmId { get; set; }

        [StoredProcAttributes.Name("KpmName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string KpmName { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }

        //[StoredProcAttributes.Name("OwnerUserId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int? OwnerUserId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("KpmTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmTypeId { get; set; }

        [StoredProcAttributes.Name("KpmSubTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmSubTypeId { get; set; }

        [StoredProcAttributes.Name("KpmOf")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmOf { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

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

    public class OrgKpmUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("KpmId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int KpmId { get; set; }

        [StoredProcAttributes.Name("KpmName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string KpmName { get; set; }

        [StoredProcAttributes.Name("OwnerOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OwnerOrganizationId { get; set; }
        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("KpmTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmTypeId { get; set; }

        [StoredProcAttributes.Name("KpmSubTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmSubTypeId { get; set; }

        [StoredProcAttributes.Name("KpmOf")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? KpmOf { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("KpmInvitees")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string KpmInvitees { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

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

    public class BiometricsKpmReportModel
    {
        public string BioCategoryName { get; set; }
        public decimal? MeasuredValue { get; set; }
        public int? MeasurementUnitId { get; set; }
        public string UnitName { get; set; }
        public DateTime MeasuredDate { get; set; }
        [NotMapped]
        public string DisplayDateTimeFormate
        {
            get
            {
                return this.MeasuredDate.ToLocalTime().Month + "/" + this.MeasuredDate.ToLocalTime().Day;

            }
        }
    }

    public class PlayerActivityMeasurement
    {
        public decimal? MeasuredValue1 { get; set; }
        public decimal? MeasuredValue2 { get; set; }
        public decimal? MeasuredValue3 { get; set; }
        public int? Reps { get; set; }
        public DateTime MeasuredDate { get; set; }
        [NotMapped]
        public string DisplayDateTimeFormate
        {
            get
            {
                return this.MeasuredDate.ToLocalTime().Month + "/" + this.MeasuredDate.ToLocalTime().Day;

            }
        }
        public string DefaultRankingMeasurement { get; set; }
    }

    public class MeasurementType
    {
        public int MeasurementNumber { get; set; }
        public string MeasurementTypeName { get; set; }
        public string Unit { get; set; }
    }

    public class ActivityKpmReportModel
    {
        public string PlayerName { get; set; }

        public string ActivityName { get; set; }

        public string DefaultRankingMeasurement { get; set; }

        [JsonIgnore]
        public int? MeasurementUnitId1 { get; set; }
        [JsonIgnore]
        public int? MeasurementUnitId2 { get; set; }
        [JsonIgnore]
        public int? MeasurementUnitId3 { get; set; }
        //[JsonIgnore]
        public string MeasurementTypeName1 { get; set; }
        //[JsonIgnore]
        public string MeasurementTypeName2 { get; set; }
        //[JsonIgnore]
        public string MeasurementTypeName3 { get; set; }
       // [JsonIgnore]
        public string UnitName1 { get; set; }
        //[JsonIgnore]
        public string UnitName2 { get; set; }
       // [JsonIgnore]
        public string UnitName3 { get; set; }

        private List<MeasurementType> _types;
        public List<MeasurementType> MeasurementTypes
        {
            get
            {
                //if (!string.IsNullOrEmpty(MeasurementTypeName1))
                //{
                //    _types.Add(new MeasurementType() { MeasurementNumber = 1, MeasurementTypeName = MeasurementTypeName1, Unit = UnitName1 });
                //}
                //if (!string.IsNullOrEmpty(MeasurementTypeName2))
                //{
                //    _types.Add(new MeasurementType() { MeasurementNumber = 2, MeasurementTypeName = MeasurementTypeName2, Unit = UnitName2 });
                //}
                //if (!string.IsNullOrEmpty(MeasurementTypeName3))
                //{
                //    _types.Add(new MeasurementType() { MeasurementNumber = 3, MeasurementTypeName = MeasurementTypeName3, Unit = UnitName3 });
                //}
                return _types;
            }
            set
            {
                _types = new List<MeasurementType>();
                if (!string.IsNullOrEmpty(MeasurementTypeName1))
                {
                    _types.Add(new MeasurementType() { MeasurementNumber = 1, MeasurementTypeName = MeasurementTypeName1, Unit = UnitName1 });
                }
                if (!string.IsNullOrEmpty(MeasurementTypeName2))
                {
                    _types.Add(new MeasurementType() { MeasurementNumber = 2, MeasurementTypeName = MeasurementTypeName2, Unit = UnitName2 });
                }
                if (!string.IsNullOrEmpty(MeasurementTypeName3))
                {
                    _types.Add(new MeasurementType() { MeasurementNumber = 3, MeasurementTypeName = MeasurementTypeName3, Unit = UnitName3 });
                }
            }
        }
        public List<PlayerActivityMeasurement> Measurements { get; set; }
    }

    public class StatMeasurement
    {
        public int? StatValue { get; set; }
        public DateTime MeasuredDate { get; set; }
    }
    public class StatsKpmReportModel
    {
        public string PlayerName { get; set; }
        public string StatName { get; set; }
        public List<StatMeasurement> Measurements { get; set; }
    }

    //public class SoccerStatsKpmReportModel
    //{
    //    public string PlayerName { get; set; }
    //    public string StatName { get; set; }
    //    public List<StatMeasurement> Measurements { get; set; }
    //}

    public class KpmSportsType
    {
        public string sportsType { get; set; }
    }

    public class OrgKpmPlayer
    {
        public Int64 RowNumber { get; set; }
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public DateTime? BirthDate { get; set; }
        public string UserProfileImage { get; set; }
    }

    public class OrgKpmPlayerListPagination : PaginationModel
    {
        public List<OrgKpmPlayer> KpmPlayers { get; set; }
    }
}
