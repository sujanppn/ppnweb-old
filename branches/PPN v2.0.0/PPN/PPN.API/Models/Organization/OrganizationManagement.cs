using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models.Organization
{
    public class OrgManagementModel
    {
        public int ManagementId { get; set; }
        
        [Required(ErrorMessage = "The Name is required.")]
        public string FullName { get; set; }
        //[Required]
        public string DesignationId { get; set; }
        public string ReportTo { get; set; }

        public int? ReportToId { get; set; }
        [Display(Name = "Email address")]
        [Required(ErrorMessage = "The Email Address is required.")]
        [EmailAddress(ErrorMessage = "Invalid Email Address.")]
        public string Email { get; set; }
        //[Required]
        public string HomePhone { get; set; }
       /// [Required]
        public string OfficePhone { get; set; }

        public string Designation { get; set; }
        [Required]
        public int OrganizationId { get; set; }


    }

    public class OrgManagementDetail 
    {
        public int OrgManagementDetailId { get; set; }
        public int ManagementId { get; set; }
        public int DesignationId { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }

        public string Designation { get; set; }
    }

    public class OrgManagementHeirarchy
    {
        public int? ReportToId { get; set; }

        public string ReportToName { get; set; }
        public string ReportToDesignation { get; set; }
        public string ReportToDesigntionId { get; set; }
        public string ReportToHomePhoneNo { get; set; }
        public string ReportToOfficePhoneNo { get; set; }
        public string ReportToEmail { get; set; }
        public int ReporterManagementId { get; set; }
        public string ReporterFullName { get; set; }
        public string ReporterDesignation { get; set; }
        public string ReporterDesigntionId { get; set; }
        public string ReporterHomePhoneNo { get; set; }
        public string ReporterOfficePhoneNo { get; set; }
        public string ReporterEmail { get; set; }
        public int DisplayOrder { get; set; }
    }

    public class OrgManagementHeirarchyFinal
    {
        public int? ReportToId { get; set; }

        public string ReportToName { get; set; }
        public List<OrgManagementHeirarchy> orgManagementHeirarchy  { get; set; }
    }
}