using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IAuthRefreshTokenService //: IService<AuthRefreshToken>
    {
        Task<bool> ExpireRefreshToken(string deviceId, string userName);
        Task<bool> ExpireRefreshTokenByRefreshToken(string refreshToken);
        Task<bool> ExpireRefreshToken(string userName);
      
    }

     public class AuthRefreshTokenService: IAuthRefreshTokenService
   // public class AuthRefreshTokenService : Service<AuthRefreshToken>, IAuthRefreshTokenService
    {
         private readonly PPNContextSp _ppnStoredProcs;
         public AuthRefreshTokenService()
         {
             _ppnStoredProcs=new PPNContextSp();
         }
           
       

        //public AuthRefreshTokenService(IRepositoryAsync<AuthRefreshToken> repository)
        //    : base(repository)
        //{
        //}
        /// <summary>
        /// Expire Refresh Token by device Id
        /// </summary>
        /// <param name="deviceId"></param>
        /// <param name="userName"></param>
        /// <returns></returns>
        public async Task<bool> ExpireRefreshToken(string deviceId, string userName)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@DeviceId", deviceId);
            p[1] = new SqlParameter("@UserName", userName);
            var sb = new StoredProc("[sp.AuthRefreshToken.SetExpire]");
            _ppnStoredProcs.ExecSp(sb, p);
            return true;

            //try
            //{
            //    var authRefreshToken = Query(x => x.DeviceId == deviceId && x.UserInfo.UserName == userName && x.ExpiredDate == null).Select().SingleOrDefault();

            //    if (authRefreshToken != null)
            //    {
            //        authRefreshToken.ExpiredDate = DateTime.UtcNow;
            //        Update(authRefreshToken);
            //        return true;
            //    }
            //    return false;
            //}
            //catch (Exception)
            //{
            //    return false;
            //}
        }

        public async Task<bool> ExpireRefreshTokenByRefreshToken(string refreshToken)
        {

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@TokenGuid", refreshToken);
            var sb = new StoredProc("[sp.AuthRefreshToken.SetExpire]");
             _ppnStoredProcs.ExecSp(sb, p);
            return true;

           
            //try
            //{
            //    var authRefreshToken = Query(x => x.TokenGuid == refreshToken&& x.ExpiredDate == null).Select().SingleOrDefault();
            //    if (authRefreshToken != null)
            //    {
            //        authRefreshToken.ExpiredDate = DateTime.UtcNow;
            //        Update(authRefreshToken);
            //        return true;
            //    }
            //    return false;
            //}
            //catch (Exception)
            //{
            //    return false;
            //}
        }


        /// <summary>
        /// Clear all Refresh Token by username
        /// </summary>
        /// <param name="userName"></param>
        /// <returns></returns>
        public async Task<bool> ExpireRefreshToken(string userName)
        {

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserName", userName);
            var sb = new StoredProc("[sp.AuthRefreshToken.SetExpire]");
            _ppnStoredProcs.ExecSp(sb, p);
            return true;
            //try
            //{
            //    var authRefreshTokens = Query(x => x.UserInfo.UserName == userName && x.ExpiredDate == null).Select().ToList();
            //    if (authRefreshTokens.Count > 0)
            //    {
            //        foreach (var authRefreshToken in authRefreshTokens)
            //        {
            //            authRefreshToken.ExpiredDate = DateTime.UtcNow;
            //            Update(authRefreshToken);
            //        }
            //        return true;
            //    }
            //    return false;
            //}
            //catch (Exception)
            //{
            //    return false;
            //}
        }
       

    }

    public interface IMobileDeviceService //: IService<MobileDevice>
    {
        IEnumerable<MobileDeviceModel> GetUserMobileDevices(int userId);
        IList<MobileDeviceModel> GetUserMobileDevices(int[] userIds);

        void DeactivateMobileDevice(string deviceRegistrationId);
        void DeactivateAllMobileDevice(int userId);
    }

    public class MobileDeviceService :  IMobileDeviceService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public MobileDeviceService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        //public MobileDeviceService(IRepositoryAsync<MobileDevice> repository)
        //    : base(repository)
        //{
        //    _ppnStoredProcs = new PPNContextSp();
        //}

        public IEnumerable<MobileDeviceModel> GetUserMobileDevices(int userId)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserIds", userId.ToString());
            var sb = new StoredProc("[sp.MobileDevice.Active.Get]", typeof(MobileDeviceModel));
            var rl = _ppnStoredProcs.ExecSp(sb, p);
            var data = rl.ToList<MobileDeviceModel>();
            return data;

            //var mobileDevices = Query(x => x.UserId == userId && x.Active).Select();
            //return mobileDevices;
        }

        public IList<MobileDeviceModel> GetUserMobileDevices(int[] userIds)
        {
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserIds", string.Join(",", userIds));
            var sb = new StoredProc("[sp.MobileDevice.Active.Get]", typeof(MobileDeviceModel));
            var rl = _ppnStoredProcs.ExecSp(sb, p);
            var data = rl.ToList<MobileDeviceModel>();
            return data;
            //var mobileDevices = Query(x => userIds.Contains(x.UserId) && x.Active).Select().ToList();
            //return mobileDevices;
        }

        public void DeactivateMobileDevice(string deviceRegistrationId)
        {

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@RegistrationId", deviceRegistrationId);
            var sb = new StoredProc("[sp.MobileDevice.Deactive]");
            _ppnStoredProcs.ExecSp(sb, p);
            //var devices = Query(x => x.PushNotificationsRegistrationId == deviceRegistrationId &&x.Active).Select().ToList();
            //foreach (var device in devices)
            //{
            //    device.Active = false;
            //    device.UpdatedDate = DateTime.UtcNow;
            //    Update(device);
            //}
        }

        public void DeactivateAllMobileDevice(int userId)
        {

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);
            var sb = new StoredProc("[sp.MobileDevice.Deactive]");
            _ppnStoredProcs.ExecSp(sb, p);

            //var devices = Query(x => x.UserId==userId&&x.Active).Select().ToList();
            //foreach (var device in devices)
            //{
            //    device.Active = false;
            //    device.UpdatedDate = DateTime.UtcNow;
            //    Update(device);
            //}
        }
    }
}
