using System;
using System.ComponentModel.DataAnnotations;

namespace PPN.API.ViewModel
{
    public class OrgDiscountInputViewModel
    {
        public int? DiscountId { get; set; }
        [Required]
        [Display(Name = "Description")]
        public string DiscountName { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        [Required]
        public int DiscountTypeId { get; set; }
        public bool UsePercentage { get; set; }
        public decimal DiscountPercentage { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal MaximumDiscountAmount { get; set; }
        [Required]
        [Display(Name = "Start Date")]
        public DateTime? EffectiveDate { get; set; }

        [Required]
        [Display(Name = "End Date")]
        public DateTime? EffectiveToDate { get; set; }
        public bool? RequiresCouponCode { get; set; }
        [Required]
        [Display(Name = "Discount code")]
        public string CouponCode { get; set; }
        public int? LimitationTimes { get; set; }

    }
    public class OrgDiscountGetViewModel
    {
        public int? DiscountId { get; set; }
        public string DiscountName { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public string CouponCode { get; set; }
        public int? LimitationTimes { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public bool? ActiveDiscountOnly { get; set; }
        public string DiscountTypeLookupName { get; set; }

    }

    public class DiscountAppliedToEventInputViewModel
    {
        public int[] DiscountIds { get; set; }
        [Required]
        public int? EventMetaId { get; set; }

    }

    public class DiscountAppliedToEventGetViewModel
    {
        [Required]
        public int? DiscountId { get; set; }
        public Int64? EventMetaId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }

    }
}