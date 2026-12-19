using PPN.API.ViewModelService;
using PPN.Service.User;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/UserInfo")]
    public class UserInfoController : ApiController
    {

        //private readonly CustomUserManager _userManager;
        private readonly IUserProfileService _userProfileService;
        private readonly CustomUserManager _userManager;
        private readonly UserInfoService _userInfoService;

        public UserInfoController(IUserProfileService userProfileService,UserInfoService userInfoService)
        {
            _userProfileService = userProfileService;
            _userManager = Startup.UserManagerFactory();
            _userInfoService = userInfoService;
        }

        [HttpGet]
        [Route("GetPlayerPublicProfile/{playerId}")]
        public async Task<IHttpActionResult> GetPlayerPublicProfile(int playerId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _userProfileService.GetPlayerPublicProfile(playerId, user.UserId, rootUrl: WebConfigurationManager.AppSettings["ApiURL"]);
            return Ok(data);
        }

        [HttpGet]
        [Route("GetUserName/{userId}")]
        public async Task<IHttpActionResult> GetUserName(int userId)
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var userIdarray = new int[]{userId};
            var data = _userInfoService.GetUserNames(userIdarray);
            return Ok(data);
        }

        [Authorize]
        [HttpGet]
        [Route("CheckEmailVerified")]
        public async Task<IHttpActionResult> CheckEmailVerified()
        {
            var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _userProfileService.CheckEmailVerified(user.UserId);
            return Ok(data);
        }

    }
}
