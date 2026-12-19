using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.GameManagement
{
    public class GameRosterTeamScoreInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("GameRosterId")]
        [StoredProcAttributes.ParameterType(SqlDbType.BigInt)]
        public Int64 GameRosterId { get; set; }

        [StoredProcAttributes.Name("AssignedEventUmpires")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AssignedEventUmpires { get; set; }

        [StoredProcAttributes.Name("GameTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GameTypeId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("IsHomeGame")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsHomeGame { get; set; }

        [StoredProcAttributes.Name("TeamScore")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? TeamScore { get; set; }

        [StoredProcAttributes.Name("OpponentTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OpponentTeamId { get; set; }
        

        [StoredProcAttributes.Name("OpponentTeamName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string OpponentTeamName { get; set; }

        [StoredProcAttributes.Name("OpponentScore")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OpponentScore { get; set; }

        [StoredProcAttributes.Name("ShortNotes")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ShortNotes { get; set; }

        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Notes { get; set; }

        [StoredProcAttributes.Name("ArrivalTime")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ArrivalTime { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        //[StoredProcAttributes.Name("OrganizationId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Int)]
        //public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }

    #region GameRosterTeamScoreModel

    public class GameRosterTeamScoreModel
    {
        public int GameStatId { get; set; }
        public Int64 GameRosterId { get; set; } //Season team detail
        public int GameTypeId { get; set; }
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public string OpponentTeamName { get; set; }

        public string Opponent { get; set; }
        public int? OpponentTeamId { get; set; }

        public bool? IsHomeGame { get; set; }
        public int? TeamScore { get; set; }
        public int? OpponentScore { get; set; }
        public string ShortNotes { get; set; }
        public string Notes { get; set; }
        public int ArrivalTime { get; set; }
        public string ArrivalTimeName { get; set; }
        public DateTime EventDate { get; set; }
        public string EventTitle { get; set; }
        public string TeamImage { get; set; }

        public string Location { get; set; }

        public string GameRosterStatus { get; set; }

        public string EventUmpires { get; set; }
        public int[] AssignedEventUmpires
        {
            get
            {
                return (!string.IsNullOrEmpty(EventUmpires)) ? Array.ConvertAll<string, int>(EventUmpires.Split(','), Convert.ToInt32) : new int[0];
            }
            set
            {
                if (!string.IsNullOrEmpty(EventUmpires))
                {
                    value = Array.ConvertAll<string, int>(EventUmpires.Split(','), Convert.ToInt32);
                }
            }
        }

    }


   
    #endregion

    public class GameRosterScoreAndUmpireInfoModel : GameRosterTeamScoreModel
    {
        public List<OrgUmpiresModel> OrgUmpires { get; set; }
        public List<AssignedEventUmpiresModel> AssignedEventUmpiresDetails { get; set; }
    }
    
    public class OrgUmpiresModel
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string CoachTitle { get; set; }
        public string UserStatusName { get; set; }
    }
    
    public class AssignedEventUmpiresModel
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string CoachTitle { get; set; }
    }
}
