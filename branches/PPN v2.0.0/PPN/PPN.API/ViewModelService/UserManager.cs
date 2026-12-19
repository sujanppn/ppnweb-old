using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Microsoft.AspNet.Identity;
using System.Threading.Tasks;
using PPN.Service;
using PPN.Entities.Models;
using Repository.Pattern.Repositories;
using PPN.Entities;
using PPN.API.Providers;
using System.Configuration;
using PPN.API.Helper;
using PPN.Entities.Models.User;


namespace PPN.API.ViewModelService
{
    public interface ICustomUserManager
    {
        Task<UserInfo> FindAsync(string userName, string password);
        Task<bool> IsEmailConfirmedAsync(string userId);
        string[] FindNames(int[] userIds);
        //Task<IdentityResult> ChangePasswordAsync(int userId, string currentPassword, string newPassword);
        Task<UserInfo> FindExternalAsync(UserLoginInfo loginInfo);

        bool IsVerifyCurrentPassword(UserInfo user, string password);


    }
    public class CustomUserManager : UserManager<UserInfo>, ICustomUserManager
    {
        //public UserInfoStore<UserInfo> UserStore { get; set; }
        public CustomUserManager(UserInfoStore<UserInfo> userStore)
            : base(userStore)
        {
            //We can retrieve Old System Hash Password and can encypt or decrypt old password using custom approach.
            //When we want to reuse old system password as it would be difficult for all users to initiate pwd change as per Idnetity Core hashing.
            this.PasswordHasher = new OldSystemPasswordHasher();
            this.UserTokenProvider = new CustomUserTokenProvider();

        }

        public override Task<UserInfo> FindAsync(string userName, string password)
        {
            Task<UserInfo> user = FindByNameAsync(userName);
            if (user == null || user.Result == null)
            {
                user = base.FindByEmailAsync(userName);
            }
            Task<UserInfo> taskInvoke = Task<UserInfo>.Factory.StartNew(() =>
                {
                    if (user != null && user.Result != null)
                    {
                        //Verify one time pass
                        if (password != string.Empty && password.ToLower() == user.Result.OneTimePass.ToString().ToLower())
                        {
                            user.Result.OneTimePass = null;
                            base.UpdateAsync(user.Result);
                            return user.Result;
                        }

                        //Verify Password...
                        PasswordVerificationResult result = this.PasswordHasher.VerifyHashedPassword(user.Result.UserPassword, password);
                        if (result == PasswordVerificationResult.Success)
                        {
                            //Return User Profile Object...
                            //So this data object will come from Database we can write custom ADO.net to retrieve details/
                            return user.Result;
                            //applicationUser.UserName = "san";                                              
                            //return applicationUser;
                        }
                    }
                    return null;
                });
            return taskInvoke;
        }

        public override Task<bool> IsEmailConfirmedAsync(string userId)
        {
            return base.IsEmailConfirmedAsync(userId);

        }

        //public Task SendEmailAsync(int userId, string subject, string body)
        //{
        //    UserInfo user = base.FindByIdAsync(userId.ToString()).Result;

        //    if (user != null)
        //    {
        //        var objAppSettingsReader = new AppSettingsReader();
        //        var from = objAppSettingsReader.GetValue("NotificationEmail", typeof(string)).ToString();
        //        var fromname = objAppSettingsReader.GetValue("EmailFromName", typeof(string)).ToString();
        //        string toAddress = user.UserEmail;
        //        return Task.FromResult(new EmailHelper().SendEmail(from, toAddress, subject, body, fromname, null, null));
        //    }
        //    else
        //    {
        //        return Task.FromResult(0);
        //    }
        //}

        public string[] FindNames(int[] userIds)
        {
            var users = this.Users.Where(x => userIds.Contains(x.UserId) && x.DeletedDate == null).Select(x => x.UserName).ToArray();
            return users;
        }
        public int? FindUserIdByGuid(Guid? guid)
        {
            var user = this.Users.FirstOrDefault(x => x.UserCode == guid);
            if (user != null)
                return user.UserId;
            return null;
        }
        internal Task<IdentityResult> ChangePasswordAsync(int userId, string currentPassword, string newPassword)
        {
            return base.ChangePasswordAsync(userId.ToString(), currentPassword, newPassword);
        }

        public async Task<IdentityResult> SetEmailAsync(UserInfo user, string newEmail, string userPassword, bool isSystem = false)
        {
            PasswordVerificationResult verifyPass = this.PasswordHasher.VerifyHashedPassword(user.UserPassword, userPassword);
            if (verifyPass == PasswordVerificationResult.Success || isSystem == true)
            {
                try
                {
                    var userWithNewEmail = await base.FindByEmailAsync(newEmail);
                    if (userWithNewEmail != null)
                    {
                        return IdentityResult.Failed(new string[1] { "Email already exists." });
                    }
                    var response = await base.SetEmailAsync(user.UserId.ToString(), newEmail);
                    return response;
                }
                catch (Exception ex)
                {

                }
            }
            return IdentityResult.Failed(new string[1] { "Invalid data." });
        }

        public IdentityResult SetEmail(UserInfo user, string newEmail, string userPassword)
        {
            PasswordVerificationResult verifyPass = this.PasswordHasher.VerifyHashedPassword(user.UserPassword, userPassword);
            if (verifyPass == PasswordVerificationResult.Success)
            {
                try
                {
                    var userWithNewEmail = base.FindByEmailAsync(newEmail).Result;
                    if (userWithNewEmail != null)
                    {
                        return IdentityResult.Failed(new string[1] { "Email already exists." });
                    }
                    var response = base.SetEmailAsync(user.UserId.ToString(), newEmail);
                    return response.Result;
                }
                catch (Exception ex)
                {

                }
            }

            return IdentityResult.Failed(new string[1] { "Invalid data." });
        }

        public IdentityResult SetUserName(UserInfo user, string newUserName, string userPassword)
        {
            PasswordVerificationResult verifyPass = this.PasswordHasher.VerifyHashedPassword(user.UserPassword, userPassword);


            if (verifyPass == PasswordVerificationResult.Success)
            {
                user.UserName = newUserName;
                var response = base.UpdateAsync(user);
                return response.Result;
            }

            return IdentityResult.Failed(new string[1] { "Invalid data." });
        }

        public bool IsVerifyCurrentPassword(UserInfo user, string password)
        {
            PasswordVerificationResult verifyPass = this.PasswordHasher.VerifyHashedPassword(user.UserPassword, password);

            if (verifyPass == PasswordVerificationResult.Success)
            {
                return true;
            }
            else
            {
                return false;
            }
        }

        public void HasFirstLoggedIn(UserInfo user)
        {
            user.FirstLoggedin = true;
        }

        internal bool IsFirstLogin(UserInfo user)
        {
            return !(user.FirstLoggedin ?? false);
        }

        public async Task<UserInfo> FindExternalAsync(UserLoginInfo loginInfo)
        {
            Task<UserInfo> user = FindAsync(loginInfo);
            Task<UserInfo> taskInvoke = Task<UserInfo>.Factory.StartNew(() =>
            {
                if (user != null && user.Result != null)
                {
                    return user.Result;
                }
                return null;
            });
            return await taskInvoke;
        }


    }

    /// <summary>
    /// Use Custom approach to verify password
    /// </summary>
    public class OldSystemPasswordHasher : PasswordHasher
    {
        public override string HashPassword(string password)
        {
            return EncryptionHelper.Encrypt(password);
        }

        public override PasswordVerificationResult VerifyHashedPassword(string hashedPassword, string providedPassword)
        {

            var hashPasswordInner = HashPassword(providedPassword);

            //Here we will place the code of password hashing that is there in our current solution.This will take cleartext anad hash
            if (hashedPassword == hashPasswordInner)
            {
                return PasswordVerificationResult.Success;
            }
            else
            {
                return PasswordVerificationResult.Failed;
            }
        }
    }
}