using System;
using System.ComponentModel.DataAnnotations;
using ExpressiveAnnotations.Attributes;

namespace PPN.API.ViewModel
{
    public class ProfileVideoLinksInputViewModel
    {
        public int? UserLibraryId { get; set; }
        [Required]
        [Display(Name = "Title")]
        public string FileTitle { get; set; }
        [Required]
        [Display(Name = "Url")]
        public string FileUrl { get; set; }

        [Required]
        public int? SportsId { get; set; }

        public int? DisplayOrder { get; set; }

        [StringLength(2000, ErrorMessage = "The Description field cannot be longer than 2000 characters ")]
        public string Description { get; set; }
        public int? UserId { get; set; }
        // [RequiredIf("UserId>0")]
        [Display(Name = "OrganizationId")]
        public int? OrgId { get; set; }

        public int? CategoryId { get; set; }
    }
    public class UserLibraryViewModel
    {
        public int UserLibraryId { get; set; }
        public string FileName { get; set; }
        public Guid FileGuid { get; set; }
        public string FileType { get; set; }
        public bool IsPublic { get; set; }
        public bool ShowInProfile { get; set; }
    }

    public class UserLibrarySaveViewModel
    {
        public int UserLibraryId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public int? DisplayOrder { get; set; }

        public string FileTitle { get; set; }
        public bool IsPublic { get; set; }
        public bool ShowInProfile { get; set; }
        public int? SportsId { get; set; }
        public string Description { get; set; }
        public int? UserId { get; set; }
        public string SavedFileName { get; set; }
        public int? OrgId { get; set; }
        public int? CategoryId { get; set; }
    }

    public class BracketLibrarySaveViewModel
    {
        public int BracketLibraryId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public int? DisplayOrder { get; set; }

        public string FileTitle { get; set; }
        public bool IsPublic { get; set; }
        public bool ShowInProfile { get; set; }
        public int? SportsId { get; set; }
        public string Description { get; set; }
        public int? UserId { get; set; }
        public string SavedFileName { get; set; }
        public int? OrgId { get; set; }
        public int? CategoryId { get; set; }

        // SeasonId is passed only for uploading league bracket images by Admin coach from Playoff menu
        // In all other cases, it is not required
        public int? SeasonId { get; set; }
    }

    public class UploadVideoModel
    {

        public string UploadVideoTitle { get; set; }

    }

    public class IdOrgIdModel
    {
        public int? Id { get; set; }
        public int? OrgId { get; set; }
        public int? UserId { get; set; }
    }

    //public class UploadFileViewModel
    //{
    //    public string FileTitle { get; set; }
    //    public string Description { get; set; }
    //    public int? SportsId { get; set; }
    //    public int? UserId { get; set; }
    //    public string SavedFileName { get; set; }
    //}

    public class ProfileImageVideo_InputModel
    {
        public int? SportsId { get; set; }
        public int? UserId { get; set; }
        public Guid? UserGuid { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
    }

    public class FileData
    {
        public string ContentType { get; set; }
        public string Base64 { get; set; }
        public string FileName { get; set; }
    }

    public class VideoCategoryViewModel
    {
        public int OrgId { get; set; }
        public int SportId { get; set; }
       
    }
}