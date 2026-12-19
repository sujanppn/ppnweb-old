using System;
using System.Configuration;
using System.Linq;
using System.Threading.Tasks;
using Elmah;
using Microsoft.Owin.Security;
using Microsoft.Owin.Security.Infrastructure;
using PPN.API.Helper;
using PPN.Entities;
using PPN.Entities.Models.User;
using Repository.Pattern.Infrastructure;

namespace PPN.API.Providers
{
    // sample persistence of refresh tokens
    // this is not production ready!
    public class RefreshTokenProvider : IAuthenticationTokenProvider
    {
        //private static ConcurrentDictionary<string, AuthenticationTicket> _refreshTokens = new ConcurrentDictionary<string, AuthenticationTicket>();
        //private readonly IAuthRefreshTokenService _authRefreshTokenService;
        //private readonly IMobileDeviceService _mobileDeviceService;

        //public RefreshTokenProvider(IAuthRefreshTokenService authRefreshTokenService, IMobileDeviceService mobileDeviceService)
        //{
        //    _authRefreshTokenService = authRefreshTokenService;
        //    _mobileDeviceService = mobileDeviceService;
        //}

        public async Task CreateAsync(AuthenticationTokenCreateContext context)
        {
            var guid = Guid.NewGuid().ToString();
            var clientId = context.OwinContext.Get<string>("as:client_id");
            var ipAddress = context.Request.RemoteIpAddress;
            // maybe only create a handle the first time, then re-use for same client
            // copy properties and set the desired lifetime of refresh token
            double refreshTokenExpireTime = clientId == null ? Convert.ToDouble(ConfigurationManager.AppSettings["RefreshTokenExpireTime"]) : Convert.ToDouble(ConfigurationManager.AppSettings["DeviceRefreshTokenExpireTime"]);
            var refreshTokenProperties = new AuthenticationProperties(context.Ticket.Properties.Dictionary)
            {
                IssuedUtc = context.Ticket.Properties.IssuedUtc,
                ExpiresUtc = DateTime.UtcNow.AddMinutes(refreshTokenExpireTime)
            };
           
            using (var ppnContext = new PPNContext())
            {
                var userId = context.OwinContext.Get<int>("as:UserId");
                var deviceType = context.OwinContext.Get<string>("as:deviceType");
                var hashedToken = context.OwinContext.Get<string>("as:hashedToken");

                
                //// Token will be auto invalid when its lifetime finishes.
                //// set expired date for previous tokens logged on from the same requesting device.
                var authRefreshTokens = ppnContext.AuthRefreshToken.Where(x => x.DeviceId == clientId && x.DeviceType == deviceType && x.UserId == userId && x.TokenGuid == hashedToken && x.ExpiredDate == null).ToList();
                foreach (var authRefreshToken in authRefreshTokens)
                {
                    authRefreshToken.ExpiredDate = DateTime.UtcNow;
                    ppnContext.Entry(authRefreshToken).Entity.ObjectState = ObjectState.Modified;
                }
                // create new refresh token in db.
                var newAuthRefreshToken = new AuthRefreshToken
                {
                    DeviceId = clientId,
                    RemoteIp = ipAddress,
                    DeviceType = deviceType,
                    IssuedDate = DateTime.UtcNow,
                    TokenGuid = EncryptionHelper.GetHash(guid),
                    ProtectedTicket = context.SerializeTicket(),
                    UserId = userId
                };
                
                ppnContext.AuthRefreshToken.Add(newAuthRefreshToken);

                if (!(string.IsNullOrEmpty(clientId) || string.IsNullOrEmpty(deviceType)))
                {
                    // set inactive for other user's using same device
                    // add user's mobile device to the repository 
                    var existingMobile = ppnContext.MobileDevice.FirstOrDefault(x => x.PushNotificationsRegistrationId == clientId && x.Active);
                    if (existingMobile != null)
                    {
                        if (existingMobile.UserId != userId)
                        {
                            existingMobile.Active = false;
                            ppnContext.Entry(existingMobile).Entity.ObjectState = ObjectState.Modified;

                            var mobileDevice = new MobileDevice
                            {
                                Active = true,
                                CreatedDate = DateTime.UtcNow,
                                PushNotificationsRegistrationId = clientId,
                                DeviceId = clientId,
                                SmartphonePlatform = deviceType,
                                UserId = userId
                            };
                            ppnContext.MobileDevice.Add(mobileDevice);
                            ppnContext.Entry(mobileDevice).Entity.ObjectState = ObjectState.Added;
                        }
                    }
                    else
                    {
                        var mobileDevice = new MobileDevice
                        {
                            Active = true,
                            CreatedDate = DateTime.UtcNow,
                            PushNotificationsRegistrationId = clientId,
                            DeviceId = clientId,
                            SmartphonePlatform = deviceType,
                            UserId = userId
                        };
                        ppnContext.MobileDevice.Add(mobileDevice);
                        ppnContext.Entry(mobileDevice).Entity.ObjectState = ObjectState.Added;
                    }
                }
                
                ppnContext.Entry(newAuthRefreshToken).Entity.ObjectState = ObjectState.Added;
                try
                {
                    ppnContext.SaveChanges();
                }
                catch (Exception ex)
                {
                    ErrorSignal.FromCurrentContext().Raise(ex);
                }

                //var refreshTokenTicket = new AuthenticationTicket(context.Ticket.Identity, refreshTokenProperties);

                ////_refreshTokens.TryAdd(guid, context.Ticket);
                //_refreshTokens.TryAdd(guid, refreshTokenTicket);
            }

            // consider storing only the hash of the handle
            //When this refresh token is set, previous token will become invalid.
            context.SetToken(guid);
        }

        /// <summary>
        /// Called when request is made with refresh token.
        /// This is used to expire all the tokens of the user requested from the same device.
        /// </summary>
        public async Task ReceiveAsync(AuthenticationTokenReceiveContext context)
        {
            var clientId = context.OwinContext.Get<string>("as:client_id");
            
            string hashedTokenId = EncryptionHelper.GetHash(context.Token);

            using (var ppnContext = new PPNContext())
            {
                var userId = context.OwinContext.Get<int?>("as:UserId");
                var deviceType = context.OwinContext.Get<string>("as:deviceType");
                var authRefreshTokens = ppnContext.AuthRefreshToken.Where(x => x.UserId == userId && x.DeviceId == clientId && x.DeviceType == deviceType && x.TokenGuid == hashedTokenId && x.ExpiredDate == null).ToList();
                foreach (var authRefreshToken in authRefreshTokens)
                {
                    context.DeserializeTicket(authRefreshToken.ProtectedTicket);

                    authRefreshToken.ExpiredDate = DateTime.UtcNow;
                    ppnContext.Entry(authRefreshToken).Entity.ObjectState = ObjectState.Modified;
                }
                ppnContext.SaveChanges();
            }

            //AuthenticationTicket ticket;
            //if (_refreshTokens.TryRemove(context.Token, out ticket))
            //{
            //    context.SetTicket(ticket);
            //}
        }

        public void Create(AuthenticationTokenCreateContext context)
        {
             CreateAsync(context);
        }

        public void Receive(AuthenticationTokenReceiveContext context)
        {
            ReceiveAsync(context);
        }
    }
}