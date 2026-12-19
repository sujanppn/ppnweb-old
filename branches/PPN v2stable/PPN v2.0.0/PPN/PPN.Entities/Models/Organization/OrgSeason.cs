using System;
using System.ComponentModel.DataAnnotations.Schema;
using System.Data.Entity.Core.Metadata.Edm;
using System.Globalization;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Organization
{
    public class OrgSeason : Entity
    {
        public int SeasonId { get; set; }
        public int OrganizationId { get; set; }
        public string SeasonName { get; set; }

        public DateTime? SeasonStartDate { get; set; }
        public DateTime? SeasonEndDate { get; set; }
        public DateTime? RegisterStartDate { get; set; }
        public DateTime? RegisterEndDate { get; set; }
     
        public string SeasonState { get; set; }
        public string SeasonColor { get; set; }

        //public byte SeasonStartMonth { get; set; }
        //public byte SeasonStartDay { get; set; }
        //public byte SeasonEndMonth { get; set; }
        //public byte SeasonEndDay { get; set; }
        //public byte RegisterStartMonth { get; set; }
        //public byte RegisterStartDay { get; set; }
        //public byte RegisterEndMonth { get; set; }
        //public byte RegisterEndDay { get; set; }
        public bool IsActive { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        [ForeignKey("OrganizationId")]
        public virtual OrganizationInfo OrganizationInfo { get; set; }

        //[NotMapped]
        //public virtual string FromToString {
        //    get
        //    {
        //        if (DateTimeFormatInfo.CurrentInfo == null) return "";
        //        var data = DateTimeFormatInfo.CurrentInfo.GetMonthName(this.SeasonStartMonth) + " " + this.SeasonStartDay + "  to  " +
        //                   DateTimeFormatInfo.CurrentInfo.GetMonthName(this.SeasonEndMonth) + " " + this.SeasonEndDay;
        //        return data;
        //    }
       
        
        //}
    }
}
