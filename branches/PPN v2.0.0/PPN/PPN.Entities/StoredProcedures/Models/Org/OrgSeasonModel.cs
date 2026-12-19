using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgSeasonSelectModel
    {
        public int SeasonId { get; set; }
        public string SeasonName { get; set; }
        public DateTime SeasonStartDate { get; set; }
        public DateTime SeasonEndDate { get; set; }
    }
    
    public class OrgSeasonSelectPublicModel
    {
        public int SeasonId { get; set; }
        public string SeasonName { get; set; }
    }

    public class OrgSeasonSelectPagination
    {
        public List<OrgSeasonSelectModel> Seasons { get; set; }
        public Pagination Pagination { get; set; }
    }


    public class OrgSeasonTeamSelectModel
    {
        public int SeasonTeamId { get; set; }
        public string SeasonTeamName { get; set; }
        public string RosterPhoto { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string Gender { get; set; }

        public string TeamType { get; set; }
        public string PlayingCategory { get; set; }
        public string Division { get; set; }
       
    }

    public class OrgSeasonTeamSelectPagination
    {
        public List<OrgSeasonTeamSelectModel> Teams { get; set; }
        public Pagination Pagination { get; set; }
    }

    public class OrgSeasonTeamSelectInputModel
    {
        [StoredProcAttributes.Name("SeasonId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("RootURL")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string RootURL { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }

        [StoredProcAttributes.Name("ShowApprovedOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowApprovedOnly { get; set; }
    }

}
