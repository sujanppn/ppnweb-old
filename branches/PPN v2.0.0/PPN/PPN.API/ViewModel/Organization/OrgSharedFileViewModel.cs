using System.ComponentModel.DataAnnotations;
using System.IO;

namespace PPN.API.ViewModel.Organization
{
    /// <summary>
    /// File shared by Organization
    /// </summary>
    public class OrgSharedFileViewModel
    {
        /// <summary>
        /// File Id
        /// </summary>
        public int? FileId { get; set; }

        /// <summary>
        /// File Name
        /// </summary>
        /// 
        [Display(Name = "File Name")]
        public string Filename { get; set; }

        /// <summary>
        /// File Path
        /// </summary>
        public string FilePath { get; set; }

        /// <summary>
        /// Extension of the uploaded file.
        /// </summary>
        public string FileExtension { get; set; }

        /// <summary>
        /// Name of the file originally uploaded.
        /// </summary>
        public string DisplayName { get; set; }

        /// <summary>
        /// Organization Id
        /// </summary>
        public int OrganizationId { get; set; }

        /// <summary>
        /// Document Type
        /// </summary>
        /// 
        [Required(ErrorMessage = "Document Type is required.")]
        [Display(Name = "Document Type")]
        public int DocumentTypeId { get; set; }

        /// <summary>
        /// If document is replaced or not
        /// </summary>
        public bool? IsOverrideDoc { get; set; }

        public string ShareWith { get; set; }
    }

    /// <summary>
    /// Delete File shared by Organization
    /// </summary>
    public class OrgSharedFileDeleteViewModel {
        /// <summary>
        /// File Id
        /// </summary>
        public int FileId { get; set; }

        /// <summary>
        /// Organization Id
        /// </summary>
        public int OrganizationId { get; set; }
    }
}