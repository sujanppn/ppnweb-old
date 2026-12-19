using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Security.Claims;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models;
using PPN.Service.ExternalLogin;

namespace PPN.API.ViewModelService
{
    public interface IExternalLoginViewModelService
    {
        CommonResponseModel UpdateExternalLogin(ExternalLoginUpdate_InputViewModel model);
        CommonResponseModel GetExternalLogin(int userId, string providerName);
        ExternalLoginData FromIdentity(ClaimsIdentity identity);
        string ValidateClientAndRedirectUri(HttpRequestMessage request, ref string redirectUriOutput);
    }
    public class ExternalLoginViewModelService : IExternalLoginViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IExternalLoginService _extLoginService;

        public ExternalLoginViewModelService(IExternalLoginService extLoginService)
        {
            _userManager = Startup.UserManagerFactory();
            _extLoginService = extLoginService;
        }

        public CommonResponseModel UpdateExternalLogin(ExternalLoginUpdate_InputViewModel model)
        {
            //var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            
            var input = new ExternalLogin_UpdateInput
            {
                ExternalIdentifier = model.ExternalIdentifier,
                OAuthAccessToken = model.OAuthAccessToken,
                ProviderName = model.ProviderName,
                DisplayIdentifier = model.DisplayIdentifier,
                Email = model.Email,
                OAuthToken = model.OAuthToken,
                //ReturnPrimaryID = "",
                MsgType = "",
                MsgText = "",
                UserId = model.UserId
            };
            _extLoginService.UpdateExternalLogin(ref input);
            if (input.MsgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = input.MsgText } }, IsError = true };
                return returndata;
            }
            var outputModel = new CommonResponseModel();
            return outputModel;
        }
        
        public CommonResponseModel GetExternalLogin(int userId, string providerName)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            
            var input = new ExternalLogin_GetInput
            {
                UserId = userId,
                ProviderName = providerName
            };
            var data = _extLoginService.GetExternalLogin(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue>() { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public ExternalLoginData FromIdentity(ClaimsIdentity identity)
        {
            if (identity == null)
            {
                return null;
            }

            Claim providerKeyClaim = identity.FindFirst(ClaimTypes.NameIdentifier);

            if (providerKeyClaim == null || String.IsNullOrEmpty(providerKeyClaim.Issuer) || String.IsNullOrEmpty(providerKeyClaim.Value))
            {
                return null;
            }

            if (providerKeyClaim.Issuer == ClaimsIdentity.DefaultIssuer)
            {
                return null;
            }

            return new ExternalLoginData
            {
                LoginProvider = providerKeyClaim.Issuer,
                ProviderKey = providerKeyClaim.Value,
                UserName = identity.FindFirstValue(ClaimTypes.Email), //identity.FindFirstValue(ClaimTypes.Name),
                ExternalAccessToken = identity.FindFirstValue("ExternalAccessToken"),
                Email = identity.FindFirstValue(ClaimTypes.Email),
                FirstName = identity.FindFirstValue("first_name"),
                LastName = identity.FindFirstValue("last_name")
            };
        }

        public string ValidateClientAndRedirectUri(HttpRequestMessage request, ref string redirectUriOutput)
        {

            Uri redirectUri;

            var redirectUriString = CommonHelper.GetQueryString(request, "redirect_uri");

            if (string.IsNullOrWhiteSpace(redirectUriString))
            {
                return "redirect_uri is required";
            }

            bool validUri = Uri.TryCreate(redirectUriString, UriKind.Absolute, out redirectUri);

            if (!validUri)
            {
                return "redirect_uri is invalid";
            }

            var clientId = CommonHelper.GetQueryString(request, "client_id");

            if (string.IsNullOrWhiteSpace(clientId))
            {
                return "client_Id is required";
            }

            //var client = AuthContext.Clients.Find(clientId);

            //if (client == null)
            //{
            //    return string.Format("Client_id '{0}' is not registered in the system.", clientId);
            //}

            //if (!string.Equals(client.AllowedOrigin, redirectUri.GetLeftPart(UriPartial.Authority), StringComparison.OrdinalIgnoreCase))
            //{
            //    return string.Format("The given URL is not allowed by Client_id '{0}' configuration.", clientId);
            //}

            redirectUriOutput = redirectUri.AbsoluteUri;

            return string.Empty;

        }

    }
}