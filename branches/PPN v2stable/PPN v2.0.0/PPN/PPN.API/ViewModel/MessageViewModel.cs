using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;

namespace PPN.API.ViewModel
{
    public class MessageViewModel
    {

    }

    public class MessageSignatureViewModel
    {
        public int? OrganizationId { get; set; }
        public string Signature { get; set; }
        [Required]
        public bool UseSignature { get; set; }
    }

    public class SendUserProfileToEmailViewModel
    {
        [Required]
        public string Subject { get; set; }
        public string Text { get; set; }
        public string[] Members { get; set; }
        [Required]
        public int? OrganizationId { get; set; }
        public int[] RecruitingCoach { get; set; }
        public bool? IsPreviewMessage { get; set; }
        public string DisplayFields { get; set; }
        [NotMapped]
        public string MembersXML
        {
            get
            {
                var model = "<Members>";
                if (Members != null && Members.Any())
                {
                    foreach (var item in Members)
                    {
                        //attendees format "1053:Team"
                        var split = item.Split(':');


                        if (split.Count() <= 1) continue;
                        var type = split[1].ToCharArray()[0];
                        if (split[1] == "EM")
                        {
                            model += string.Format("<Member><MemberId>{0}</MemberId><MemberType>{1}</MemberType></Member>", split[0], "EM");
                        }
                        else
                        {
                            model += string.Format("<Member><MemberId>{0}</MemberId><MemberType>{1}</MemberType></Member>", split[0], type);
                        }
                    }
                }
                model += "</Members>";
                return model;
            }
        }
        public string OrgSportsName { get; set; }
    }
}