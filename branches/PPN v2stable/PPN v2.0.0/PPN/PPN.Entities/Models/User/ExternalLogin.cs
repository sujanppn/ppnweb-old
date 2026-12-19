using System;
using System.ComponentModel.DataAnnotations.Schema;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.User
{
    public partial class ExternalLogin : Entity
    {
        public ExternalLogin()
        {
        }
        public int ExternalLoginId { get; set; }
        public string ExternalIdentifier { get; set; }
        public string DisplayIdentifier { get; set; }
        public string Email { get; set; }
        public string OAuthAccessToken { get; set; }
        public string OAuthToken { get; set; }
        public string ProviderName { get; set; }
        public int? UserId { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }

    }
   
}