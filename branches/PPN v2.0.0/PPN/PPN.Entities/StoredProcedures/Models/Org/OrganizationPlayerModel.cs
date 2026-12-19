using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models
{

    public class OrgPlayerGetInput
    {

        [StoredProcAttributes.Name("PlayerUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerUserId{ get; set; }

        [StoredProcAttributes.Name("PlayerId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SportsId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public class OrganizationPlayerModel
    {
        public int CoachId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string PhoneNumber { get; set; }
        public string UserEmail { get; set; }
        public string ReportToFullName { get; set; }
        public string UserProfileImage { get; set; }
    }


    public class OrgPlayer_Pagination {
        public List<OrganizationPlayerModel> OrgPlayers { get; set; }
        public Pagination pagination { get; set; } 
    }


    public class OrgAllowEditPlayerProfileInput
    {

        [StoredProcAttributes.Name("AllowPlayerProfileEditXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AllowPlayerProfileEditXML { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class OrgCoachAllowEditPlayerProfileInput
    {

        [StoredProcAttributes.Name("AllowPlayerProfileEditXML")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AllowPlayerProfileEditXML { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }


}
