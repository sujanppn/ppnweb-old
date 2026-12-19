using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgSharedFileModel
    {
        [StoredProcAttributes.Name("FileId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int FileId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("DocumentTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int DocumentTypeId { get; set; }

        [StoredProcAttributes.Name("Filename")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Filename { get; set; }

        [StoredProcAttributes.Name("FileExtension")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string FileExtension { get; set; }

        [StoredProcAttributes.Name("FileLocation")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string FileLocation { get; set; }

        [StoredProcAttributes.Name("UploadedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UploadedBy { get; set; }


        [StoredProcAttributes.Name("ShareWith")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ShareWith { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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

    public class OrgSharedFileDeleteModel
    {
        [StoredProcAttributes.Name("FileId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int FileId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("FilePath")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(4000)]
        public string FilePath { get; set; }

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


    public class OrgUploadDocForPlayerDeleteModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserDocId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserDocId { get; set; }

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class OrgSharedFileGetModel
    {
        public int FileId { get; set; }
        public int DocumentTypeId { get; set; }
        public string DocumentTypeName { get; set; }
        public string Filename { get; set; }
        public int OrganizationId { get; set; }
        public string FileLocation { get; set; }
        public string UploadedBy { get; set; }
        public DateTime UploadedOn { get; set; }

        public string ShareWith { get; set; }

        public string ThumbImagePath { get; set; }
    }
}
