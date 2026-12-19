using Microsoft.Win32;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Configuration;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Configuration;
using System.Web.Script.Serialization;
using System.Xml;
using System.Xml.Serialization;
using System.Xml.XPath;

namespace PPN.API.Helper
{
    public class UtilityHelpers
    {
        public static bool IsValidEmailAddressByRegex(string mailAddress)
        {
            var mailIdPattern = new Regex(@"[\w-]+@([\w-]+\.)+[\w-]+");

            if (!string.IsNullOrEmpty(mailAddress) && mailIdPattern.IsMatch(mailAddress))
            {
                return true;
            }
            return false;
        }
        static bool invalid = false;
        private static string  DomainMapper(Match match)
        {
            // IdnMapping class with default property values.
            IdnMapping idn = new IdnMapping();

            string domainName = match.Groups[2].Value;
            try
            {
                domainName = idn.GetAscii(domainName);
            }
            catch (ArgumentException)
            {
                invalid = true;
            }
            return match.Groups[1].Value + domainName;
        }
        public static bool IsValidEmail(string strIn)
        {
             invalid = false;
            if (String.IsNullOrEmpty(strIn))
                return false;

            // Use IdnMapping class to convert Unicode domain names. 
            try
            {
                strIn = Regex.Replace(strIn, @"(@)(.+)$", DomainMapper,
                                      RegexOptions.None, TimeSpan.FromMilliseconds(200));
            }
            catch (RegexMatchTimeoutException)
            {
                return false;
            }

            if (invalid)
                return false;

            // Return true if strIn is in valid e-mail format. 
            try
            {
                return Regex.IsMatch(strIn,
                      @"^(?("")("".+?(?<!\\)""@)|(([0-9a-z]((\.(?!\.))|[-!#\$%&'\*\+/=\?\^`\{\}\|~\w])*)(?<=[0-9a-z])@))" +
                      @"(?(\[)(\[(\d{1,3}\.){3}\d{1,3}\])|(([0-9a-z][-\w]*[0-9a-z]*\.)+[a-z0-9][\-a-z0-9]{0,22}[a-z0-9]))$",
                      RegexOptions.IgnoreCase, TimeSpan.FromMilliseconds(250));
            }
            catch (RegexMatchTimeoutException)
            {
                return false;
            }
        }
        public static bool RecaptchaValidate(string request)
        {

            var enableRecaptcha = ConfigurationManager.AppSettings["EnableRecaptcha"];
            if (enableRecaptcha != "true")
            {
                return true;
            }

            var recaptchaSecret = ConfigurationManager.AppSettings["RecaptchaSecret"];
           
           // return true; 
            string Response = request; //Request["g-recaptcha-response"];//Getting Response String Appned to Post Method
            bool Valid = false;
            //Request to Google Server
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create(" https://www.google.com/recaptcha/api/siteverify?secret="+recaptchaSecret+"&response=" + Response);
            try
            {
                //Google recaptcha Responce 
                using (WebResponse wResponse = req.GetResponse())
                {
                    using (StreamReader readStream = new StreamReader(wResponse.GetResponseStream()))
                    {
                        string jsonResponse = readStream.ReadToEnd();
                        JavaScriptSerializer js = new JavaScriptSerializer();
                        MyObject data = js.Deserialize<MyObject>(jsonResponse);// Deserialize Json 
                        Valid = Convert.ToBoolean(data.success);
                    }
                }
                return Valid;
            }
            catch (WebException ex)
            {
                return false;
            }
        }
        public class MyObject
        {
            public string success { get; set; }
        }

        public static Image ConvertToImage(string base64Image)
        {
            //get a temp image from bytes, instead of loading from disk
            //data:image/gif;base64,
            //this image is a single pixel (black)
            byte[] bytes = Convert.FromBase64String(base64Image);

            Image image;
            using (MemoryStream ms = new MemoryStream(bytes))
            {
                image = Image.FromStream(ms);
            }

            return image;
        }


        /// <summary>
        /// Resize the image to the specified width and height.
        /// </summary>
        /// <param name="image">The image to resize.</param>
        /// <param name="width">The width to resize to.</param>
        /// <param name="height">The height to resize to.</param>
        /// <returns>The resized image.</returns>
        public static Bitmap ResizeImage(Image image, int destinationSizeWidth, int destinationSizeHeight)
        {
            var originalWidth = image.Width;
            var originalHeight = image.Height;

           
            //how many units are there to make the original length
            var hRatio = (float)originalHeight / destinationSizeHeight;
            var wRatio = (float)originalWidth / destinationSizeWidth;

            //get the shorter side
            var ratio = Math.Min(hRatio, wRatio);

            var hScale = Convert.ToInt32(destinationSizeHeight * ratio);
            var wScale = Convert.ToInt32(destinationSizeWidth * ratio);

            //start cropping from the center
            var startX = (originalWidth - wScale) / 2;
            var startY = (originalHeight - hScale) / 2;

            //crop the image from the specified location and size
            var sourceRectangle = new Rectangle(startX, startY, wScale, hScale);

            //the future size of the image
            var bitmap = new Bitmap(destinationSizeWidth, destinationSizeHeight);

            //fill-in the whole bitmap
            var destinationRectangle = new Rectangle(0, 0, bitmap.Width, bitmap.Height);

            //generate the new image
            using (var g = Graphics.FromImage(bitmap))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(image, destinationRectangle, sourceRectangle, GraphicsUnit.Pixel);
            }

            return bitmap;



            //using (var graphics = Graphics.FromImage(destImage))
            //{

            //    graphics.CompositingMode = CompositingMode.SourceCopy;
            //    graphics.CompositingQuality = CompositingQuality.HighQuality;
            //    graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
            //    graphics.SmoothingMode = SmoothingMode.HighQuality;
            //    graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;

            //    using (var wrapMode = new ImageAttributes())
            //    {
            //        wrapMode.SetWrapMode(WrapMode.Tile);
            //        graphics.DrawImage(image, destRect, 0, 0, image.Width, image.Height, GraphicsUnit.Pixel, wrapMode);
            //    }
            //}

            //return destImage;
        }


        /// <summary>
        /// Gets the MIME type corresponding to the extension of the specified file name.
        /// </summary>
        /// <param name="fileName">The file name to determine the MIME type for.</param>
        /// <returns>The MIME type corresponding to the extension of the specified file name, if found; otherwise, null.</returns>
        public static string GetContentType(string fileName)
        {
            var extension = Path.GetExtension(fileName);

            if (String.IsNullOrWhiteSpace(extension))
            {
                return null;
            }

            var registryKey = Registry.ClassesRoot.OpenSubKey(extension);

            if (registryKey == null)
            {
                return null;
            }

            var value = registryKey.GetValue("Content Type") as string;

            return String.IsNullOrWhiteSpace(value) ? null : value;
        }

        public static string GetEnumDescription(Enum value)
        {
            FieldInfo fi = value.GetType().GetField(value.ToString());

            if (fi == null)
                return "";
            DescriptionAttribute[] attributes =
                (DescriptionAttribute[])fi.GetCustomAttributes(
                typeof(DescriptionAttribute),
                false);

            if (attributes != null &&
                attributes.Length > 0)
                return attributes[0].Description;
            else
                return value.ToString();
        }

        public static Dictionary<string, string> GetDictionaryFromClass(Type objectType)
        {
            Dictionary<string, string> result = new Dictionary<string, string>();
            result = objectType.GetProperties().ToDictionary(x => x.Name, x => x.GetValue(objectType, null).ToString());

            return result;
        }
        public static Dictionary<string, string> GetCommonLookupStatus(Type objectType)
        {
            Dictionary<string, string> result = new Dictionary<string, string>();
            result = objectType.GetProperties().ToDictionary(x => x.Name, x => x.GetValue(objectType, null).ToString());

            return result;
        }

        public static string Serialize<T>(T dataToSerialize, string customRootName= "")
        {
            try
            {
                XmlSerializer serializer = new XmlSerializer(typeof(T));
                if (customRootName != string.Empty)
	            {
		            serializer = new XmlSerializer(typeof(T), new XmlRootAttribute(customRootName));
	            }
                
                StringBuilder builder = new StringBuilder();
                XmlWriterSettings settings = new XmlWriterSettings();
                settings.OmitXmlDeclaration = true;
                XmlSerializerNamespaces ns = new XmlSerializerNamespaces();
                ns.Add("", "");
                using (XmlWriter stringWriter = XmlWriter.Create(builder, settings))
                {
                    serializer.Serialize(stringWriter, dataToSerialize, ns);
                    return builder.ToString();
                }
            }
            catch
            {
                throw;
            }
        }

        public static string XmlSerialize<T>(T dataToSerialize)
        {
            try
            {
                XmlDocument xmlDoc = new XmlDocument();
                XPathNavigator xNav = xmlDoc.CreateNavigator();

                XmlSerializer x = new XmlSerializer(dataToSerialize.GetType());
                using (var xs = xNav.AppendChild())
                {
                    x.Serialize(xs, dataToSerialize);
                }
                return xmlDoc.OuterXml;
            }
            catch
            {
                throw;
            }
        }

        public static string GetAppSettings(string key)
        {
            return WebConfigurationManager.AppSettings[key];
        }

        public static string RemoveRootUrl(string val)
        {
            val = val.Replace(UtilityHelpers.GetAppSettings("ApiURL"), "");
            val = val.Replace("https://api.ppnsports.com", "");
            val = val.Replace("http://api.ppnsports.com", "");
            val = val.Replace("http://devapi.ppnsports.com", "");
            val = val.Replace("https://devapi.ppnsports.com", "");
            return val;
        }

        public static string MyDictionaryToJson(Dictionary<string, List<string>> dict)
        {
            var entries = dict.Select(d =>
                string.Format("\"{0}\": \"[{1}]\"", d.Key, string.Join(",", d.Value)));
            return "{" + string.Join(",", entries) + "}";
        }

        public static string MyDictionaryToJson(Dictionary<string, string> dict)
        {
            var entries = dict.Select(d =>
                string.Format("\"{0}\": \"{1}\"", d.Key, d.Value));
            return "{" + string.Join(",", entries) + "}";
        }

        public static dynamic ToDynamicObject(IDictionary<string, object> source)
        {
            ICollection<KeyValuePair<string, object>> someObject = new System.Dynamic.ExpandoObject();
            source.ToList().ForEach(someObject.Add);
            return someObject;
        }

        public static string ReplaceLastOccurrence(string source, string find, string replace)
        {
            int place = source.LastIndexOf(find);

            if (place == -1)
                return source;

            string result = source.Remove(place, find.Length).Insert(place, replace);
            return result;
        }
    }
}