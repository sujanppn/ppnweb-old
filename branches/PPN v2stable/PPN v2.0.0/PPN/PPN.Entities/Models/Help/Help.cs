using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Help
{
    public class HelpContent:Entity
    {
        public int Id { get; set; }
        [MaxLength(1024)]
        public string SeName { get; set; }
        [MaxLength(1024)]
        public string Title { get; set; }
        public string Description { get; set; }
        public bool IsActive { get; set; }
        public int DisplayOrder { get; set; }
        [MaxLength(50)]
        public string CssClass { get; set; }
        public int? ParentId { get; set; }
        [MaxLength(1024)]
        public string FileUrl { get; set; }

       // public HttpPostedFileBase File { get; set; }
      

    }

    public partial class PPNPressRelease_GetInput
    {
        [StoredProcAttributes.Name("PPNPressReleaseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PPNPressReleaseId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PressReleaseDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? PressReleaseDate { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public partial class PPNPressRelease_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PPNPressReleaseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PPNPressReleaseId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PressReleaseDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? PressReleaseDate { get; set; }

        [StoredProcAttributes.Name("PressReleaseTitle")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PressReleaseTitle { get; set; }

        [StoredProcAttributes.Name("PressReleaseBody")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PressReleaseBody { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class PPNPressReleaseModel
    {
        public int PPNPressReleaseId { get; set; }
        public DateTime PressReleaseDate { get; set; }
        public string PressReleaseTitle { get; set; }
        public string PressReleaseBody { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }

    }

    public class PPNPressReleasePagination : PaginationModel
    {
        public List<PPNPressReleaseModel> PressRelease { get; set; }
    }

}
