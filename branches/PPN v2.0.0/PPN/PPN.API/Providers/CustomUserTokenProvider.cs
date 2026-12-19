using Microsoft.AspNet.Identity;
using PPN.API.Models;
using PPN.Entities.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using PPN.Entities.Models.User;

namespace PPN.API.Providers
{
    public class CustomUserTokenProvider : IUserTokenProvider<UserInfo, string>
    {
        public Task<string> GenerateAsync(string purpose, UserManager<UserInfo, string> manager, UserInfo user)
        {
            Guid token = Guid.NewGuid();
            //custom token generation logic
            //insert new row of ResetToken
            manager.UpdateAsync(user);
            return Task.FromResult(token.ToString());
        }

        public Task<bool> IsValidProviderForUserAsync(UserManager<UserInfo, string> manager, UserInfo user)
        {
            throw new NotImplementedException();
        }

        public Task NotifyAsync(string token, UserManager<UserInfo, string> manager, UserInfo user)
        {
            throw new NotImplementedException();
        }

        public Task<bool> ValidateAsync(string purpose, string token, UserManager<UserInfo, string> manager, UserInfo user)
        {
            throw new NotImplementedException();
            //how to validate if token here is same as token in GenerateAsync?            
        }
    }
}