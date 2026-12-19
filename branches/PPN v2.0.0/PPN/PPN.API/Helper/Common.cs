using Newtonsoft.Json;
using PPN.API.ViewModel;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Configuration;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Reflection;
using System.Security.Claims;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Web;
using System.Web.Configuration;
using System.Web.Hosting;
using System.Web.Mvc;
using System.Web.Routing;
using ModelStateDictionary = System.Web.Http.ModelBinding.ModelStateDictionary;

namespace PPN.API.Helper
{


    class NameValueCollectionMapper<T> where T : new()
    {
        private static readonly Regex _regex = new Regex(@"\[(?<value>.*?)\]", RegexOptions.Compiled | RegexOptions.Singleline);
        public static T Map(NameValueCollection nvc, string rootObjectName)
        {
            var result = new T();
            foreach (string kvp in nvc.AllKeys)
            {
                if (!kvp.StartsWith(rootObjectName))
                    throw new Exception("All keys should start with " + rootObjectName);
                var match = _regex.Match(kvp.Remove(0, rootObjectName.Length));

                if (match.Success)
                {
                    // build path in a form of [Documents, 0, DocumentID]-like array
                    var path = new List<string>();
                    while (match.Success)
                    {
                        path.Add(match.Groups["value"].Value);
                        match = match.NextMatch();
                    }
                    // this is object we currently working on                                      
                    object currentObject = result;
                    for (int i = 0; i < path.Count; i++)
                    {
                        bool last = i == path.Count - 1;
                        var propName = path[i];
                        int index;
                        if (int.TryParse(propName, out index))
                        {
                            // index access, like [0]
                            var list = currentObject as IList;
                            if (list == null)
                                throw new Exception("Invalid index access expression"); // more info here
                                                                                        // get the type of item in that list (i.e. Document)
                            var args = list.GetType().GetGenericArguments();
                            var listItemType = args[0];
                            if (last)
                            {
                                // may need more sophisticated conversion from string to target type
                                list[index] = Convert.ChangeType(nvc[kvp], Nullable.GetUnderlyingType(listItemType) ?? listItemType);
                            }
                            else
                            {
                                // if not initialized - initalize
                                var next = index < list.Count ? list[index] : null;
                                if (next == null)
                                {
                                    // handle IList case in a special way here, since you cannot create instance of interface                                    
                                    next = Activator.CreateInstance(listItemType);
                                    // fill with nulls if not enough items yet
                                    while (index >= list.Count)
                                    {
                                        list.Add(null);
                                    }
                                    list[index] = next;
                                }
                                currentObject = next;
                            }
                        }
                        else
                        {
                            var prop = currentObject.GetType().GetProperty(propName, BindingFlags.Instance | BindingFlags.Public);
                            if (last)
                            {
                                // may need more sophisticated conversion from string to target type
                                prop.SetValue(currentObject, Convert.ChangeType(nvc[kvp], Nullable.GetUnderlyingType(prop.PropertyType) ?? prop.PropertyType));
                            }
                            else
                            {
                                // if not initialized - initalize
                                var next = prop.GetValue(currentObject);
                                if (next == null)
                                {
                                    // TODO: handle IList case in a special way here, since you cannot create instance of interface                                    
                                    next = Activator.CreateInstance(prop.PropertyType);
                                    prop.SetValue(currentObject, next);
                                }
                                currentObject = next;
                            }
                        }
                    }
                }
            }
            return result;
        }
    }

   
    /// <summary>
    /// 
    /// </summary>
    public static class CommonHelper
    {

        public static string ExcelColumnFromNumber(int column)
        {
            string columnString = "";
            decimal columnNumber = column;
            while (columnNumber > 0)
            {
                decimal currentLetterNumber = (columnNumber - 1) % 26;
                char currentLetter = (char)(currentLetterNumber + 65);
                columnString = currentLetter + columnString;
                columnNumber = (columnNumber - (currentLetterNumber + 1)) / 26;
            }
            return columnString;
        }
        public static T DictionaryToObject<T>(IDictionary<string, string> dict) where T : new()
        {
            var t = new T();
            PropertyInfo[] properties = t.GetType().GetProperties();

            foreach (PropertyInfo property in properties)
            {
                if (!dict.Any(x => x.Key.Equals(property.Name, StringComparison.InvariantCultureIgnoreCase)))
                    continue;

                KeyValuePair<string, string> item = dict.First(x => x.Key.Equals(property.Name, StringComparison.InvariantCultureIgnoreCase));

                // Find which property type (int, string, double? etc) the CURRENT property is...
                Type tPropertyType = t.GetType().GetProperty(property.Name).PropertyType;

                // Fix nullables...
                Type newT = Nullable.GetUnderlyingType(tPropertyType) ?? tPropertyType;

                // ...and change the type
                object newA = Convert.ChangeType(item.Value, newT);
                t.GetType().GetProperty(property.Name).SetValue(t, newA, null);
            }
            return t;
        }

        public static KeyValuePair<object, object> Cast<K, V>(this KeyValuePair<K, V> kvp)
        {
            return new KeyValuePair<object, object>(kvp.Key, kvp.Value);
        }

        public static KeyValuePair<T, V> CastFrom<T, V>(Object obj)
        {
            return (KeyValuePair<T, V>)obj;
        }

        public static KeyValuePair<object, object> CastFrom(Object obj)
        {
            var type = obj.GetType();
            if (type.IsGenericType)
            {
                if (type == typeof(KeyValuePair<,>))
                {
                    var key = type.GetProperty("Key");
                    var value = type.GetProperty("Value");
                    var keyObj = key.GetValue(obj, null);
                    var valueObj = value.GetValue(obj, null);
                    return new KeyValuePair<object, object>(keyObj, valueObj);
                }
            }
            throw new ArgumentException(" ### -> public static KeyValuePair<object , object > CastFrom(Object obj) : Error : obj argument must be KeyValuePair<,>");
        }

        public static int ReqUserId()
        {
            //Get the current claims principal
            var identity = (ClaimsPrincipal)Thread.CurrentPrincipal;

            // Get the claims values
            var userIdString = identity.Claims.Where(c => c.Type == System.Security.Claims.ClaimTypes.NameIdentifier)
                               .Select(c => c.Value).FirstOrDefault();

            return Convert.ToInt32(userIdString);

        }
        public static string[] AllowedFileExtensions()
        {
            return new string[] { ".jpg", ".mp4", ".mov", ".pdf", ".jpeg", ".png", ".doc", ".docx", ".ppt", ".pptx", ".xls", ".xlsx", ".bmp" };
        }

        public static string[] AllowedImageExtensions()
        {
            return new string[] { ".jpg", ".jpeg", ".png", ".bmp" };
        }

        public static string[] AllowedDocExtensions()
        {
            return new string[] { ".pdf",  ".doc", ".docx", ".ppt", ".pptx", ".xls", ".xlsx" };
        }

        public static string[] AllowedVideoExtensions()
        {
            return new string[] { ".mp4",".mov" };
        }

        public static string ReqUserName()
        {
           return Thread.CurrentPrincipal.Identity.Name;
        }

       
        public static string ByteToSizeWithSuffix(Int64 value, int decimalPlaces = 1)
        {

            string[] sizeSuffixes ={ "bytes", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB" };

            if (decimalPlaces < 0) { throw new ArgumentOutOfRangeException("decimalPlaces"); }
            if (value < 0) { return "-" + ByteToSizeWithSuffix(-value); }
            if (value == 0) { return string.Format("{0:n" + decimalPlaces + "} bytes", 0); }

            // mag is 0 for bytes, 1 for KB, 2, for MB, etc.
            int mag = (int)Math.Log(value, 1024);

            // 1L << (mag * 10) == 2 ^ (10 * mag) 
            // [i.e. the number of bytes in the unit corresponding to mag]
            decimal adjustedSize = (decimal)value / (1L << (mag * 10));

            // make adjustment when the value is large enough that
            // it would round up to 1000 or more
            if (Math.Round(adjustedSize, decimalPlaces) >= 1000)
            {
                mag += 1;
                adjustedSize /= 1024;
            }

            return string.Format("{0:n" + decimalPlaces + "} {1}",
                adjustedSize,
                sizeSuffixes[mag]);
        }

        public static int MaxFileSizeInMessage()
        {
            var num = 20971520;//20 MB
            try
            {
                var value = WebConfigurationManager.AppSettings["MaxFileSizeInMessage"];
                num = int.Parse(value);
            }
            catch (Exception)
            {

            }
            return num;
        }

        public static bool TrackRegistrationByGroupURL()
        {
            var result = false;
            try
            {
                var value = WebConfigurationManager.AppSettings["TrackRegistrationByGroupURL"];
                result = bool.Parse(value);
            }
            catch (Exception)
            {

            }
            return result;
        }

        /// <summary>
        /// Maps a virtual path to a physical disk path.
        /// </summary>
        /// <param name="path">The path to map. E.g. "~/bin"</param>
        /// <returns>The physical path. E.g. "c:\inetpub\wwwroot\bin"</returns>
        public static string MapPath(string path)
        {
            if (HostingEnvironment.IsHosted)
            {
                //hosted
                return HostingEnvironment.MapPath(path);
            }

            //not hosted. For example, run in unit tests
            string baseDirectory = AppDomain.CurrentDomain.BaseDirectory;
            path = path.Replace("~/", "").TrimStart('/').Replace('/', '\\');
            return Path.Combine(baseDirectory, path);
        }
        public static string GetResourceValue(string resourceName) {
            var json = File.ReadAllText(HostingEnvironment.MapPath(@"~/App_Settings/ppnResources.json"));
            var items = JsonConvert.DeserializeObject<List<PPNResourceJson>>(json);
            return items.FirstOrDefault(x => x.Name == resourceName).Message;
        }
      //  public static string 
        public static bool NotNullGreaterThanZero(int? val)
        {
            return val.HasValue && val > 0;
        }

        public static T ConvertTo<T>(this string input)
        {
            try
            {
                var converter = TypeDescriptor.GetConverter(typeof(T));
                if (converter != null)
                {
                    // Cast ConvertFromString(string text) : object to (T)
                    return (T)converter.ConvertFromString(input);
                }
                return default(T);
            }
            catch (NotSupportedException)
            {
                return default(T);
            }
        }

        public static string RenderPartial(string partialName, object model)
        {
            var iscontextNull = false;
            if (HttpContext.Current == null)
            {
                iscontextNull = true;
                HttpContext.Current = new HttpContext(new HttpRequest("", "https://ppnsports.com", ""), new HttpResponse(new StringWriter()));
            }
            var sw = new StringWriter();
            var httpContext = new HttpContextWrapper(HttpContext.Current);

            // point to an empty controller
            var routeData = new RouteData();
            routeData.Values.Add("controller", "EmptyController");

            var controllerContext = new ControllerContext(new RequestContext(httpContext, routeData), new EmptyController());
            var view = ViewEngines.Engines.FindPartialView(controllerContext, partialName).View;
            view.Render(new ViewContext(controllerContext, view, new ViewDataDictionary { Model = model }, new TempDataDictionary(), sw), sw);
            if(iscontextNull)
            {
                HttpContext.Current = null;
            }
                return sw.ToString();
        }
        class EmptyController : Controller { }



        public static object GetDictionaryValue(IDictionary<string, object> parms, string key)
        {
            return parms.Keys.Contains(key) ? parms[key] : "";
        }

        public static int UserDocumentMaxSizeInMb()
        {
            var num = 6;
            try
            {
                var value = WebConfigurationManager.AppSettings["UserDocumentMaxSizeInMb"];
                num = int.Parse(value);
            }
            catch (Exception)
            {

            }

            if (num <= 0)
                num = 6;
            return num;

        }

        public static double ConvertMegabytesToBytes(long mb)
        {
            return (mb * 1024f) * 1024f;
        }

        public static double ConvertMegabytesToKilobytes(long mb)
        {
            return mb * 1024f;
        }

        public static double ConvertBytesToMegabytes(long bytes)
        {
            return (bytes / 1024f) / 1024f;
        }

        public static double ConvertKilobytesToMegabytes(long kilobytes)
        {
            return kilobytes / 1024f;
        }


        public static int NormalUserMaxFileAllowed()
        {
            var num = 20;
            try
            {
                var value = WebConfigurationManager.AppSettings["NormalUserMaxFileAllowed"];
                num = int.Parse(value);
            }
            catch (Exception)
            {

            }

            if (num <= 0)
                num = 100;
            return num;
        }

        public static int NormalUserMaxUrlFileAllowed()
        {
            var num = 100;
            try
            {
                var value = WebConfigurationManager.AppSettings["NormalUserMaxUrlFileAllowed"];
                num = int.Parse(value);
            }
            catch (Exception)
            {
            }

            if (num <= 0)
                num = 100;
            return num;
        }


        public static string ExceptionMessage()
        {
            var value = WebConfigurationManager.AppSettings["ExceptionMessage"];
            if (string.IsNullOrEmpty(value))
                value = "";
            return value;

        }

       
        // Checking if given URL text is valid or not
        public static bool ValidateURL(string text, string expr)
        {
            bool checkValid = false;
            Console.WriteLine("The Expression: " + expr);
            MatchCollection mc = Regex.Matches(text, expr);

            foreach (Match m in mc)
            {
                return (checkValid = true);
            }
            return checkValid;
        }

        public static string RemoveTags(StringBuilder sb)
        {
            return sb.Replace("<p>", "").Replace("</p>", "").Replace("<b>", "").Replace("</b>", "").ToString();
        }
        public static string GetUsdAmount(object amount)
        {
            if (amount == null)
                amount = 0;
            try
            {
                var decimalamount = Convert.ToDecimal(amount);
                return String.Format(new CultureInfo("en-US"), "{0:C}", decimalamount);
               
            }
            catch (Exception ex)
            {
                return "$" + amount;
            }
        }

        public static string GetConfigSettingValue(string settingName)
        {
            var value = WebConfigurationManager.AppSettings[settingName];
            if (string.IsNullOrEmpty(value))
                value = "";
            return value;

        }
        public static string GetWebRootUrl()
        {
            var value = WebConfigurationManager.AppSettings["WebURL"];
            if (string.IsNullOrEmpty(value))
                value = "";
            return value;

        }
        
        public static string GetApiRootUrl()
        {
            var value = WebConfigurationManager.AppSettings["ApiURL"];
            if (string.IsNullOrEmpty(value))
                value = "";
            return value;

        }
        public static string PpnAdminBcc()
        {
            var value = WebConfigurationManager.AppSettings["PaymentEmailBCC"];
            if (string.IsNullOrEmpty(value))
                value = "";
            return value;

        }

        

        public static string PermissionMessage()
        {
            return "You do not have sufficient permissions to perform this action";
        }

        /// <summary>
        /// Get context IP address
        /// </summary>
        /// <returns>URL referrer</returns>
        public static string GetCurrentIpAddress()
        {
            try
            {
                var httpContext = HttpContext.Current;
                var result = "";

                //The X-Forwarded-For (XFF) HTTP header field is a de facto standard
                //for identifying the originating IP address of a client
                //connecting to a web server through an HTTP proxy or load balancer.
                var forwardedHttpHeader = "X-FORWARDED-FOR";
                if (!String.IsNullOrEmpty(ConfigurationManager.AppSettings["ForwardedHTTPheader"]))
                {
                    //but in some cases server use other HTTP header
                    //in these cases an administrator can specify a custom Forwarded HTTP header
                    //e.g. CF-Connecting-IP, X-FORWARDED-PROTO, etc
                    forwardedHttpHeader = ConfigurationManager.AppSettings["ForwardedHTTPheader"];
                }

                //it's used for identifying the originating IP address of a client connecting to a web server
                //through an HTTP proxy or load balancer. 
                string xff = httpContext.Request.Headers.AllKeys
                    .Where(x => forwardedHttpHeader.Equals(x, StringComparison.InvariantCultureIgnoreCase))
                    .Select(k => httpContext.Request.Headers[k])
                    .FirstOrDefault();

                //if you want to exclude private IP addresses, then see http://stackoverflow.com/questions/2577496/how-can-i-get-the-clients-ip-address-in-asp-net-mvc
                if (!String.IsNullOrEmpty(xff))
                {
                    string lastIp = xff.Split(new[] { ',' }).FirstOrDefault();
                    result = lastIp;
                }
                if (String.IsNullOrEmpty(result) && httpContext.Request.UserHostAddress != null)
                {
                    result = httpContext.Request.UserHostAddress;
                }

                //some validation
                if (result == "::1")
                    result = "127.0.0.1";
                //remove port
                if (!String.IsNullOrEmpty(result))
                {
                    int index = result.IndexOf(":", StringComparison.InvariantCultureIgnoreCase);
                    if (index > 0)
                        result = result.Substring(0, index);
                }
                return result;

            }
            catch (Exception)
            {

                return string.Empty;
            }


        }


        public static string GetYouTubeThumbnail(string youtubeUrl)
        {
            var youTubeThumb = string.Empty;
            if (youtubeUrl == "" || !youtubeUrl.Contains("youtu"))
                return "";

            if (youtubeUrl.IndexOf("=", StringComparison.Ordinal) > 0)
            {
                youTubeThumb = youtubeUrl.Split('=')[1];
            }
            else if (youtubeUrl.IndexOf("/v/", StringComparison.Ordinal) > 0)
            {
                string strVideoCode = youtubeUrl.Substring(youtubeUrl.IndexOf("/v/", StringComparison.Ordinal) + 3);
                int ind = strVideoCode.IndexOf("?", StringComparison.Ordinal);
                youTubeThumb = strVideoCode.Substring(0, ind == -1 ? strVideoCode.Length : ind);
            }
            else if (youtubeUrl.IndexOf('/') < 6)
            {
                youTubeThumb = youtubeUrl.Split('/')[3];
            }
            else if (youtubeUrl.IndexOf('/') > 6)
            {
                youTubeThumb = youtubeUrl.Split('/')[1];
            }
            if (string.IsNullOrEmpty(youTubeThumb))
                return "";

            return "https://img.youtube.com/vi/" + youTubeThumb + "/mqdefault.jpg";
        }
        public static string StandardDateWithTimeZone(DateTime dateTime, string timezone)
        {
            return Convert.ToDateTime(dateTime).ToString("M/d/yyyy h:mm tt") + " (" + timezone + ")";
        }


        public static bool IsValidEmail(string strIn)
        {
            // Return true if strIn is in valid e-mail format.
            return Regex.IsMatch(strIn, @"^([\w-\.]+)@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.)|(([\w-]+\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})(\]?)$");
        }


       

        /// <summary>
        /// Masking/hiding email address 
        /// </summary>
        /// <param name="email"></param>
        /// <returns></returns>
        public static string ObfuscateEmail(string email)
        {
            var displayCase = email;

            var partToBeObfuscated = Regex.Match(displayCase, @"[^@]*").Value;
            if (partToBeObfuscated.Length - 3 > 0)
            {
                var obfuscation = "";
                for (var i = 0; i < partToBeObfuscated.Length - 3; i++) obfuscation += "*";
                displayCase = String.Format("{0}{1}{2}{3}", displayCase[0], displayCase[1], obfuscation, displayCase.Substring(partToBeObfuscated.Length - 1));
            }
            else if (partToBeObfuscated.Length - 3 == 0)
            {
                displayCase = String.Format("{0}*{1}", displayCase[0], displayCase.Substring(2));
            }

            return displayCase;
        }


        public static List<KeyValue> GetErrorKeyVal(string error,string key="")
        {
            if (string.IsNullOrEmpty(error))
                error = CommonHelper.ExceptionMessage();
            return new List<KeyValue>
            {
                new KeyValue { Value = error, Key = key }
            };
        }

        public static List<KeyValue> GetModelStateError(ModelStateDictionary data)
        {
            var errors = new List<KeyValue>();
            foreach (var state in data)
            {
                var state1 = state;
                var keyval = state.Value.Errors.Select(error => new KeyValue { Key = state1.Key, Value = error.ErrorMessage });
                var keyValues = keyval as KeyValue[] ?? keyval.ToArray();
                foreach (var item in keyValues.Where(item => string.IsNullOrEmpty(item.Value)))
                {
                    var key = item.Key.Replace("model.", "");
                    item.Value = "Invalid " + key;
                }
                errors.AddRange(keyValues);
                // errors.AddRange(state.Value.Errors.Select(error => new KeyValue { Key = state.Key, Value = error.ErrorMessage }));
            }
            return errors;
        }
        public static List<KeyValue> GetValidationResultError(List<ValidationResult> data)
        {


            var errors = new List<KeyValue>();
            foreach (var state in data)
            {
                errors.Add(new KeyValue { Key = state.MemberNames.FirstOrDefault(), Value = state.ErrorMessage });

                // errors.AddRange(state.Errors.Select(error => new KeyValue { Key = state.Key, Value = error.ErrorMessage }));
            }
            return errors;
        }
        public static bool TryParseNullable(string text, out int? outValue)
        {
            int parsedValue;
            var success = int.TryParse(text, out parsedValue);
            outValue = success ? (int?)parsedValue : null;
            return success;
        }
        public static DateTime? DateTryParseNullable(string text)
        {
            DateTime date;
            return DateTime.TryParse(text, out date) ? date : (DateTime?)null;
        }

        /// <summary>
        /// Get Image Thumbnail for different file types
        /// </summary>
        /// <param name="extension">Extension of File</param>
        /// <returns>string</returns>
        public static string GetThumbnailIcon(string extension)
        {
            string imagefile = string.Empty;
            switch (extension)
            {
                case ".doc":
                case ".docx":
                case ".ppt":
                case ".pptx":
                case ".xls":
                case ".xlsx":
                    imagefile = "doc.png";
                    break;
                case ".pdf":
                    imagefile = "pdf.png";
                    break;
                case ".jpg":
                case ".jpeg":
                case ".png":
                    imagefile = "img.png";
                    break;
                default:
                    imagefile = "doc.png";
                    break;
            }
            return imagefile;
        }

        // If URL contains & sign, it replace it with &amp;    & is keyword in XML so must be replaced
        public static string ValidateUrlForXML(string fileurl)
        {
            string ValidURL = string.Empty;

            if (!string.IsNullOrEmpty(fileurl))
                ValidURL = fileurl.Replace("&", "&amp;");
            return ValidURL;
        }

        public static string GetQueryString(HttpRequestMessage request, string key)
        {
            var queryStrings = request.GetQueryNameValuePairs();

            if (queryStrings == null) return null;

            var match = queryStrings.FirstOrDefault(keyValue => string.Compare(keyValue.Key, key, true) == 0);

            if (string.IsNullOrEmpty(match.Value)) return null;

            return match.Value;
        }
    }
    public class TagsInputModel
    {
        public string text { get; set; }
    }
    public static class CommonEnums
    {
        public enum AddressType
        {
            Mailing = 1,
            Billing = 2,
            Shipping = 3
        }

        public enum VisibilityMode
        {
            Private = 1,
            Coach = 2,
            [Description("Coach/Parent")]
            CoachParent = 3,
            [Description("Coach/Parents/External Coach")]
            CoachParentsExternalCoach = 4,
            [Description("To Anyone Within PPN")]
            PPN = 5,
            [Description("Public (Everyone)")]
            Public = 6,
        }

        public enum VerifyTokenType
        {
            UserRegister = 1,
            SecurityQuesUpdate = 2,
            InvitePlayerOrCoach = 3
        }
    }
    public static class ChartType
    {
        public static string BAR { get { return "Bar chart"; } }
        public static string PIE { get { return "Pie chart"; } }
        public static string LIN { get { return "Line chart"; } }
        public static string PLT { get { return "Plot"; } }
        public static string FRT { get { return "Body Front"; } }
        public static string BCK { get { return "Body Back"; } }
    }
    public static class InvitationMemberType
    {

        //  -- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR
        public static string PL { get { return "PLAYER"; } }
        public static string CO { get { return "COACH"; } }
        public static string GC { get { return "GUEST COACH"; } }
        //-public static string TM { get { return "TEAM MANAGER"; } }
        // public static string SP { get { return "SPONSOR"; } }


    }
    public static class InvitationStatus
    {

        //  -- 'PL' PLAYER, 'CO' COACH, 'TM' TEAM MANAGER, 'SP' SPONSOR
        public static string P { get { return "PENDING"; } }
        public static string A { get { return "OPENED"; } }
        public static string C { get { return "CANCELLED"; } }
        public static string J { get { return "JOINED"; } }
    }
    public static class CommonLokupStatus
    {
        public static string N { get { return "New"; } }
        public static string P { get { return "In Progress"; } }
        public static string C { get { return "Completed"; } }
    }
    public class PPNResourceJson {
        public string Name { get; set; }
        public string Message { get; set; }
        public string Action { get; set; }
    }

    public static class FacebookEnums
    {
        public static Dictionary<string,string> Claims
        {
            get {
                var d = new Dictionary<string, string>();
                d.Add("FirstName", "first_name");
                d.Add("LastName", "last_name");
                //d.Add("Email", "email");
                //d.Add("FullName", "name");

                return d;
            }
        }
    }

}