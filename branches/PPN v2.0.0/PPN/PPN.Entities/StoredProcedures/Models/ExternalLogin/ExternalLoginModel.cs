using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models
{
    public partial class ExternalLogin_UpdateInput
    {
        [StoredProcAttributes.Name("ExternalIdentifier")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ExternalIdentifier { get; set; }

        [StoredProcAttributes.Name("DisplayIdentifier")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string DisplayIdentifier { get; set; }

        [StoredProcAttributes.Name("Email")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Email { get; set; }

        [StoredProcAttributes.Name("OAuthAccessToken")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OAuthAccessToken { get; set; }

        [StoredProcAttributes.Name("OAuthToken")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OAuthToken { get; set; }

        [StoredProcAttributes.Name("ProviderName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ProviderName { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        //[StoredProcAttributes.Name("ReturnPrimaryID")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        //public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }

    public partial class ExternalLogin_GetInput
    {
        [StoredProcAttributes.Name("ProviderName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ProviderName { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

    }

    public partial class ExternalLogin_GetOutput
    {
        public int ExternalLoginId { get; set; }
        public string ExternalIdentifier { get; set; }
        public string DisplayIdentifier { get; set; }
        public string Email { get; set; }
        public string OAuthAccessToken { get; set; }
        public string OAuthToken { get; set; }
        public string ProviderName { get; set; }
        public int UserId { get; set; }
    }



}
