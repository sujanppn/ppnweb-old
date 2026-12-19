using Microsoft.Owin.Security.Facebook;
using PPN.API.Helper;
using System.Collections.Generic;
using System.IdentityModel.Claims;
using System.Threading.Tasks;

namespace PPN.API.Providers
{
    public class FacebookAuthProvider : FacebookAuthenticationProvider
    {
        public override Task Authenticated(FacebookAuthenticatedContext context)
        {
            context.Identity.AddClaim(new System.Security.Claims.Claim("ExternalAccessToken", context.AccessToken));
                        
            foreach (var claim in context.User)
            {
                var claimType = string.Format("{0}", claim.Key);
                string claimValue = claim.Value.ToString();

                if (!context.Identity.HasClaim(claimType, claimValue) && FacebookEnums.Claims.ContainsValue(claimType))
                    context.Identity.AddClaim(new System.Security.Claims.Claim(claimType, claimValue, "XmlSchemaString", "Facebook"));
            }

            return Task.FromResult<object>(null);
        }
    }
}