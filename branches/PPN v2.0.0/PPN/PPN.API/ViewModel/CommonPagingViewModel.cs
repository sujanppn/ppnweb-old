using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class CommonOrgPagingViewModel
    {
    
        [Required]
        public int? OrganizationId { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }
        public string SearchText { get; set; }
        public string TimeZoneIdentifier { get; set; }
        public string Dir { get; set; }
        public string Field { get; set; }

    }

    public class CommonOrgBasicTimeZonePagingViewModel
    {
    
        [Required]
        public int? OrganizationId { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }
        public string TimeZoneIdentifier { get; set; }

    }

    

    public class CommonPagingViewModel
    {
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
        public int ShowAll { get; set; }
    }
    public class PagingSportsIdOrgIdViewModel
    {
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? ShowAll { get; set; }
        public int? OrganizationId { get; set; }
        public int? SportsId { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }

    }

    public class PlayerLicenseBillViewModel : CommonPagingViewModel
    {
        public bool? DueBillOnly { get; set; }
        public int? UserId { get; set; }
    }


    
}