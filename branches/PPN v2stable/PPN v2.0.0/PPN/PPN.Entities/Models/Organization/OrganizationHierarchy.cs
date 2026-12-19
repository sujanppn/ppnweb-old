using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Organization
{
    public class OrganizationManagement : Entity
    {
        public int ManagementId { get; set; }
        [Required(ErrorMessage = "Organization Required")]
        public int OrganizationId { get; set; }
        [Required]
        public string FullName { get; set; }
        //[Required]
        public int? DesignationId { get; set; }
        // public int PositionId { get; set; }
        public int? ReportToId { get; set; }
        public DateTime? TermBeginDate { get; set; }
        public DateTime? TermEndDate { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string Email { get; set; }
        public string HomePhone { get; set; }
        public string OfficePhone { get; set; }

        [ForeignKey("DesignationId")]
        public virtual OrgDesignation Designation { get; set; }
        [ForeignKey("ReportToId")]
        public virtual OrganizationManagement ReportTo { get; set; }
        //[ForeignKey("ManagementId")]
        public List<OrganizationManagementDetail> organizationManagementDetail { get; set; }

    }

    public class OrganizationManagementDetail :Entity
    {
        public int OrgManagementDetailId { get; set; }
        public int ManagementId { get; set; }
        public int DesignationId { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }

        public OrgDesignation Designation { get; set; }
    }
}
