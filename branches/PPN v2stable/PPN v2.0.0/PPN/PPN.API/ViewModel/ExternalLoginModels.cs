namespace PPN.API.ViewModel
{
    public class ExternalLoginUpdate_InputViewModel
    {
        public int UserId { get; set; }
        public string OAuthAccessToken { get; set; }
        public string OAuthToken { get; set; }
        public string ExternalIdentifier { get; set; }
        public string ProviderName { get; set; }
        public string DisplayIdentifier { get; set; }
        public string Email { get; set; }
    }

    public class LocalAccessTokenInputModel
    {
        public string Provider { get; set; }
        public string ExternalAccessToken { get; set; }
        public string Email { get; set; }
    }

    public class ParsedExternalAccessToken
    {
        public string user_id { get; set; }
        public string app_id { get; set; }
    }

    public class ExternalLoginData
    {
        public string LoginProvider { get; set; }
        public string ProviderKey { get; set; }
        public string UserName { get; set; }
        public string ExternalAccessToken { get; set; }
        public string Email { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }


    }
}