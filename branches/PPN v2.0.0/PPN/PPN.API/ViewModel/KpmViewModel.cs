using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text;

namespace PPN.API.ViewModel
{
    
    public class KpmInputViewModel
    {

        public int KpmId { get; set; }
        [MaxLength(60)]
        [Required]
        [Display(Name = "Kpm Name")]
        public string KpmName { get; set; }
        public int? OwnerOrganizationId { get; set; }
        // public int? OwnerUserId { get; set; }
        public int? SportsId { get; set; }
        [Required]
        [Display(Name = "Kpm Type")]
        public int? KpmTypeId { get; set; }
        public int? KpmSubTypeId { get; set; }
        public int KpmOf { get; set; }
        public bool IsActive { get; set; }
        public string[] KpmInviteeList { get; set; }

        [NotMapped]
        public string KpmInviteesXml
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<KpmInviteesArray>");

                try
                {
                    if (this.KpmInviteeList.Length > 0)
                    {
                        //colon separated P:2
                        foreach (var item in this.KpmInviteeList)
                        {
                            sb.Append("<KpmInvitees>");
                            sb.Append("<InviteeCode>" + item.Split(':')[0] + "</InviteeCode>");
                            sb.Append("<InviteeType>" + item.Split(':')[1] + "</InviteeType>");
                            sb.Append("</KpmInvitees>");
                        }

                    }
                }catch(System.Exception ex)
                {

                }
              
              
                
                sb.Append("</KpmInviteesArray>");
                return sb.ToString();
            }
        }
        public int? UserId { get; set; }
    }

    public class KpmGetInputViewModel
    {
        public string KpmName { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int? OwnerUserId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? SportsId { get; set; }
        public int? UserId { get; set; }

    }


    //KPM Param Model

    public class GetKpmLookupParamModel
    {
        public int? KpmTypeId { get; set; }
        public int? SportsId { get; set; }
        public int? KpmSubTypeId { get; set; }
    }

    public class GetKpmParamModel
    {
        public int? SportsId { get; set; }
        public int? OwnerOrganizationId { get; set; }
        public int? OwnerUserId { get; set; }
        public string KpmName { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public int? UserId { get; set; }
    }

    public class GetKpmPlayerParams
    {
        public int KpmId { get; set; }
        public int? Page { get; set; }
        public int? PageSize { get; set; }
        public bool? ShowAll { get; set; }
    }

}