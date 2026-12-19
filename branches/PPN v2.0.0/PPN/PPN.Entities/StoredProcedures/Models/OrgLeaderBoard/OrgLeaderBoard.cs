using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;
using System.Collections.Generic;
using System.Data;

namespace PPN.Entities.StoredProcedures.Models.OrgLeaderBoard
{
    public class LeaderBoardGameStatLookup
    {
        public int GameStatisticsId { get; set; }
        public string StatName { get; set; }
        public string MappedColumnName { get; set; }
    }

    public class OrgLeaderBoardSettingUpdateModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgLeaderBoardSettingId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLeaderBoardSettingId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsActivityOrStat")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string  IsActivityOrStat { get; set; }

        [StoredProcAttributes.Name("GameStatisticsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? GameStatisticsId { get; set; }

        [StoredProcAttributes.Name("PBActivityId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PBActivityId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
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
    public class OrgLeaderBoardSettingModel
    {
        public int OrgLeaderBoardSettingId { get; set; }
        public string IsActivityOrStat { get; set; }
        public int ItemId { get; set; }
        public string ItemName { get; set; }
    }

    public class OrgLeaderBoardByTypeModel
    {
        public int OrgLeaderBoardSettingId { get; set; }
        public string IsActivityOrStat { get; set; }
        public int ItemId { get; set; }
        public string ItemName { get; set; }
        private object _playerMeasuredValue;
        public object PlayerMeasuredValue
        {
            get
            {
                return _playerMeasuredValue == null ? null : JsonConvert.DeserializeObject(_playerMeasuredValue.ToString());
            }
            set { _playerMeasuredValue = value; }
        }
     
    }

    public class OrgLeaderBoardGetByTypeModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("IsActivityOrStat")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string IsActivityOrStat { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public class OrgLeaderBoardGetModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("IsActivityOrStat")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string IsActivityOrStat { get; set; }

        [StoredProcAttributes.Name("ItemId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ItemId { get; set; }

        //[StoredProcAttributes.Name("OrgLeaderBoardSettingId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int? OrgLeaderBoardSettingId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }
        
        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

    }
    public class OrgLeaderBoardModel
    {
        public string PlayerName { get; set; }
        public string ProfileImage { get; set; }
        public object MeasuredValue { get; set; }
        public string GraduationYear { get; set; }
        public string JerseyNumber { get; set; }
        public string MeasurementUnitName { get; set; }
        public int UserId { get; set; }
    }
    public class OrgLeaderBoardPagination : PaginationModel
    {
        public List<OrgLeaderBoardModel> LeaderBoard { get; set; }
    }


}
