using System;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using CodeFirstStoredProcs;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.User
{
    public class UserLibrary : Entity
    {
        public int UserLibraryId { get; set; }
        public int UserId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public int? SportsId { get; set; }
        public Guid FileGuid { get; set; }
        public string MimeType { get; set; }
        public string Codec { get; set; }
        public string FilePath { get; set; }
        public Int64 FileSizeInBytes { get; set; }
        public bool ShowInProfile { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        public bool IsPublic { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public bool? IsPrimary { get; set; }
        public string Description { get; set; }
        public int? DisplayOrder { get; set; }
        public string ThumbnailPath { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        public int? CreatedBy { get; set; }
        public int? FileCategoryId { get; set; }
        public int? OrgId { get; set; }
    }

    public class BracketLibrary : Entity
    {
        public int BracketLibraryId { get; set; }
        public int UserId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public int? SportsId { get; set; }
        public Guid FileGuid { get; set; }
        public string MimeType { get; set; }
        public string Codec { get; set; }
        public string FilePath { get; set; }
        public Int64 FileSizeInBytes { get; set; }
        public bool ShowInProfile { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        public bool IsPublic { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public bool? IsPrimary { get; set; }
        public string Description { get; set; }
        public int? DisplayOrder { get; set; }
        public string ThumbnailPath { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        public int? CreatedBy { get; set; }
        public int? FileCategoryId { get; set; }
        public int? OrgId { get; set; }
        public int? SeasonId { get; set; }
    }

    public class BracketLibraryForPublicModel
    {
        public int BracketLibraryId { get; set; }
        //public int UserId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        //public int? SportsId { get; set; }
        //public Guid FileGuid { get; set; }
        public string MimeType { get; set; }
        //public string Codec { get; set; }
        public string FilePath { get; set; }
        //public Int64 FileSizeInBytes { get; set; }
        //public bool ShowInProfile { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        //public bool IsPublic { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        //public DateTime? DeletedDate { get; set; }
        //public bool? IsPrimary { get; set; }
        public string Description { get; set; }
        //public int? DisplayOrder { get; set; }
        public string ThumbnailPath { get; set; }
        //[ForeignKey("UserId")]
        //public virtual UserInfo UserInfo { get; set; }
        //public int? CreatedBy { get; set; }
        //public int? FileCategoryId { get; set; }
        //public int? OrgId { get; set; }
        //public int? SeasonId { get; set; }
    }

    public class ProfileVideoModel
    {

        public int UserLibraryId { get; set; }
        //public int UserId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public Guid FileGuid { get; set; }
        public string MimeType { get; set; }
        public string Codec { get; set; }
        // public string FilePath { get; set; }
        public string FilePathUrl { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public bool? IsPrimary { get; set; }
        public string Description { get; set; }
        public int? DisplayOrder { get; set; }
        public string Thumbnail { get; set; }

    }

    public class CoachSpaceModel
    {
        public int? FileCnt { get; set; }
        public decimal FileSize { get; set; }
    }

    public class VideoCategoryModel
    {
        public int? RequestingUserId { get; set; }
        public string SearchText { get; set; }
        public int? SportsId { get; set; }
        public int? OrganizationId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public bool? ShowAll { get; set; }
    }

    public class FileCategoryListModel
    {
        public int FileCategoryId { get; set; }
        public string FileCategoryName { get; set; }
        public string LookupName { get; set; }
    }

    public class UserVideoListGetModel
    {
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
        public int RequestingUserId { get; set; }
        public int? SportsId { get; set; }
        public int? PageSize { get; set; }
        public int? PageNumber { get; set; }
        public bool? ShowAll { get; set; }
        public string SearchText { get; set; }
        public int? FileCategoryId { get; set; }
        public string RootUrl { get; set; }
        public Guid? Guid { get; set; }
        public int? GetVideosOfYear { get; set; }
        public int? GetVideosOfMonth { get; set; }
    }

    public class UserImageRenameModel
    {
        public int UserLibraryId { get; set; }
        public string FileTitle { get; set; }
        public string Description { get; set; }
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
    }

    public class UserVideoRenameModel: UserImageRenameModel
    {
        public int FileCategoryId { get; set; }
    }

    public class UserLibraryGetInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("GetVideosOfYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GetVideosOfYear { get; set; }

        [StoredProcAttributes.Name("GetVideosOfMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? GetVideosOfMonth { get; set; }

        [StoredProcAttributes.Name("FileType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string FileType { get; set; }

        [StoredProcAttributes.Name("FileCategoryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int FileCategoryId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("SportsId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? SportsId { get; set; }

        [StoredProcAttributes.Name("SearchText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SearchText { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool ShowAll { get; set; }
    }

    public class UserLibraryVideoListOutputModel
    {
        public Int64 RowNumber { get; set; }
        public Int64 UserLibraryId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public string FileExtension { get; set; }
        public string MimeType { get; set; }
        public string Codec { get; set; }
        public string FilePath { get; set; }
        public Int64 FilesizeInBytes { get; set; }
        public bool ShowInProfile { get; set; }
        public bool IsPublic { get; set; }
        public Guid FileGuid { get; set; }
        public string FileTitle { get; set; }
        public string FileUrl { get; set; }
        public bool? IsUrl { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsPrimary { get; set; }
        public string Description { get; set; }
        public int? SportsId { get; set; }
        public string ThumbnailPath { get; set; }
        public int FileCategoryId { get; set; }
        public DateTime CreatedDate { get; set; }
        public DateTime UpdatedDate { get; set; }
    }
}
