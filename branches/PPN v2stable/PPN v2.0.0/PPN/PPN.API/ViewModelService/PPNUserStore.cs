using Elmah;
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.EntityFramework;
using PPN.Entities;
using PPN.Entities.Models;
using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using PPN.Entities.Models.User;
using ObjectState = Repository.Pattern.Infrastructure.ObjectState;
using Repository.Pattern.DataContext;

namespace PPN.API.ViewModelService
{
    public class UserInfoStore<T>  : IUserStore<UserInfo>, IUserLoginStore<UserInfo>, IUserPasswordStore<UserInfo>, IUserEmailStore<UserInfo> where T : UserInfo
    { 
        //readonly PPNContext _context = new PPNContext();
        readonly PPNContext _context;
        public UserInfoStore(PPNContext context) 
        {
            _context = context;
        }

        public Task CreateAsync(UserInfo user)
        {
            var errors= new string[1];
            try
            {  
                var existingUser = _context.UserInfo.Count(x => (x.UserEmail == user.UserEmail || x.UserName == user.UserName) && x.DeletedDate == null);

                if (existingUser == 0)
                {    
                    _context.UserInfo.Add(user);
                    _context.Entry(user).Entity.ObjectState = ObjectState.Added;
                    _context.Configuration.ValidateOnSaveEnabled = false;
                    _context.SaveChanges();
                    return Task.FromResult(IdentityResult.Success);
                }

            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                errors[0] = ex.Message;
            }

            errors = new string[] { "Already existing user" };
            return Task.FromResult(IdentityResult.Failed(errors));
            

        }

        public Task DeleteAsync(UserInfo user)
        {
            throw new NotImplementedException();
        }

        public Task<UserInfo> FindByIdAsync(string userId)
        {
            var id = Convert.ToInt32(userId);


            var task = Task.FromResult(_context.UserInfo.FirstOrDefault(x => x.UserId == id && x.DeletedDate == null));
            return task;
           
        }

        public Task<string[]> FindNamesByIdsAsync(int[] userIds)
        {
            var task = Task.FromResult(_context.UserInfo.Where(x => userIds.Contains(x.UserId) && x.DeletedDate == null).Select(x => x.UserName).ToArray());
            return task;
        }

        public virtual Task<UserInfo> FindByNameAsync(string userName)
        {
            try
            {
                //UserInfo UserInfo = context.UserInfo.Include(x => x.MemberType).Where(x => x.UserName.ToLower() == userName.ToLower() && x.DeletedDate == null).FirstOrDefault();
                var userInfo = _context.UserInfo.Include(x => x.EditionCategory).FirstOrDefault(x => x.UserName.ToLower() == userName.ToLower() && x.DeletedDate == null);
                //userInfo.Guardian = _context.Guardian.Where(x => x.UserId == userInfo.UserId).ToList();
                return Task.FromResult(userInfo);
            }
            catch(Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);

            }

            return null;
        }

        public Task<UserInfo> FindByNameOrEmailAsync(string userNameOrEmail)
        {
            try
            {
                var userInfo = _context.UserInfo.Include(x => x.EditionCategory).FirstOrDefault(x => (x.UserName.ToLower() == userNameOrEmail.ToLower()) || (x.UserEmail.ToLower() == userNameOrEmail) && x.DeletedDate == null);
                //UserInfo UserInfo = context.UserInfo.Include(x => x.MemberType).Where(x => (x.UserName.ToLower() == userNameOrEmail.ToLower()) || (x.UserEmail.ToLower() == userNameOrEmail) && x.DeletedDate == null).FirstOrDefault();
                return Task.FromResult(userInfo);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return null;
        }

        public Task UpdateAsync(UserInfo user)
        {
            var existingUser = _context.UserInfo.Count(x => (x.UserEmail == user.UserEmail || x.UserName == user.UserName) && x.UserId != x.UserId && x.DeletedDate == null);
            if (existingUser == 0)
            {
                _context.UserInfo.Attach(user);
                user.UpdatedDate = DateTime.UtcNow;
                _context.Entry(user).Entity.ObjectState = ObjectState.Modified;
                _context.SaveChanges();
                return Task.FromResult(true);
            }

            return Task.FromResult(false);
        }

        public void Dispose()
        {
            //_context.Dispose();
        }

        public Task<string> GetPasswordHashAsync(UserInfo user)
        {
            if (user == null)
            {
                throw new ArgumentNullException("user");
            }

            return Task.FromResult(user.UserPassword);
        }

        public Task<bool> HasPasswordAsync(UserInfo user)
        {
            return Task.FromResult(user.UserPassword != null);
        }

        public Task SetPasswordHashAsync(UserInfo user, string passwordHash)
        {
            //throw new NotImplementedException();
            return Task.FromResult<string>(user.UserPassword = passwordHash);
        }

        public Task<bool> IsEmailConfirmedAsync(string userId)
        {
            int userGuid;
            if (int.TryParse(userId, out userGuid))
            {
                var isVerifiedEmail = _context.UserInfo.Where(x => x.UserId == userGuid && x.DeletedDate == null).Select(x => x.EmailVerified).FirstOrDefault();
                return Task.FromResult(isVerifiedEmail);
            }
            else
            {
                return Task.FromResult(false);
            }
        }

        public UserInfo FindByEmail(string email)
        {
            try
            {
                var userInfo = _context.UserInfo.Include(x => x.EditionCategory).FirstOrDefault(x => x.UserEmail == email && x.DeletedDate == null);
                return userInfo;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return null;
        }

        public async Task<UserInfo> FindByEmailAsync(string email)
        {
            try
            {
                var userInfo = await _context.UserInfo.Include(x => x.EditionCategory).FirstOrDefaultAsync(x => x.UserEmail == email && x.DeletedDate == null);
                //UserInfo UserInfo = context.UserInfo.Include(x => x.MemberType).Where(x => x.UserEmail == email && x.DeletedDate == null).FirstOrDefault();
                return await Task.FromResult(userInfo);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return null;
        }

        public Task<bool> GetEmailConfirmedAsync(UserInfo user)
        {
            var isVerifiedEmail = _context.UserInfo.Where(x => x.UserCode == user.UserCode && x.DeletedDate == null).Select(x => x.EmailVerified).FirstOrDefault();
            return Task.FromResult(isVerifiedEmail);
        }

        public Task SetEmailConfirmedAsync(UserInfo user,bool confirmed)
        {
            user.EmailVerified = confirmed;
            _context.UserInfo.Attach(user);

            return _context.SaveChangesAsync();
        }

        public Task<string> GetEmailAsync(UserInfo user)
        {
            return Task.FromResult(user.UserEmail);
            
        }

        public Task SetEmailAsync(UserInfo user, string email)
        {
            user.UserEmail = email;
            _context.UserInfo.Attach(user);

            return _context.SaveChangesAsync();
        }

        public async Task<UserInfo> FindAsync(UserLoginInfo loginInfo)
        {
            try
            {
                var externalLogin = await _context.ExternalLogin.Include(x => x.UserInfo).Include(y => y.UserInfo.EditionCategory).Where(x => x.ExternalIdentifier == loginInfo.ProviderKey && x.ProviderName.ToLower() == loginInfo.LoginProvider.ToLower()).FirstOrDefaultAsync();
                                
                return await Task.FromResult(externalLogin.UserInfo);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }

            return null;
        }

        public Task AddLoginAsync(UserInfo user, UserLoginInfo login)
        {
            throw new NotImplementedException();
        }

        public Task RemoveLoginAsync(UserInfo user, UserLoginInfo login)
        {
            throw new NotImplementedException();
        }

        public Task<IList<UserLoginInfo>> GetLoginsAsync(UserInfo user)
        {
            throw new NotImplementedException();
        }
    }
}