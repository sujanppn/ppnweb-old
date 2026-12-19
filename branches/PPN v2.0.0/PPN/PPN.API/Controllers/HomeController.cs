using System;
using System.Configuration;
using System.Data;
using System.Data.OleDb;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Mail;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.Configuration;
using System.Web.Mvc;
using System.Xml;
using Elmah;
using Microsoft.AspNet.Identity;
using Microsoft.Owin.Security;
using Newtonsoft.Json.Linq;
using NReco.PdfGenerator;
using NReco.VideoConverter;
using PPN.API.Helper;
using PPN.API.Models;
using PPN.API.Models.Kendoui;
using PPN.API.Providers;
using PPN.API.ViewModelService;
using Microsoft.Office.Interop.Excel;
using ClosedXML.Excel;
using ClosedXML.Extensions;

namespace PPN.API.Controllers
{
    public class HomeController : Controller
    {
        // private readonly IUserManager
        // [Authorize]
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IRecurrenceParseProvider _recurrenceParseProvider;
        private readonly ICommonNotificationViewService _messageNotifyViewService;

        public HomeController(INotificationViewModelService notificationViewModelService, IRecurrenceParseProvider recurrenceParseProvider, ICommonNotificationViewService messageNotifyViewService)
        {
            _notificationViewModelService = notificationViewModelService;
            _recurrenceParseProvider = recurrenceParseProvider;
            _messageNotifyViewService = messageNotifyViewService;
        }
        public ActionResult TestCommon()
        {
            var model=new AcademicInfoModel();
            model.Address1="AAA";
            _messageNotifyViewService.PushToClientWithData("dallas", model);
            return null;
        }
        public ActionResult TestExcel()
        {

            var workbook = new XLWorkbook(Server.MapPath("~/Content/HHTemplate.xlsx")); // load the existing excel file
            var worksheet = workbook.Worksheets.Worksheet(1);
            worksheet.Cell("B5").SetValue(22);
            worksheet.Cell("C5").SetValue(23);
            return null;

        }
        public ActionResult TestPdf()
        {
            string pdfHtml = CommonHelper.RenderPartial("~/Views/EmailTemplates/OrgLicense/InvoicePdf.cshtml", null);
          //  var pdfHtml = this.RenderPartialViewToString("EmailPDFInvoice", booking);
            var guid = Guid.NewGuid();
            var fileName = string.Format("Invoice_{0}.pdf", guid);
            var filePath = "~/Content/files/ExportFiles/" + fileName;
            var filePathServer = CommonHelper.MapPath(filePath);
            try
            {
                var htmlToPdf = new HtmlToPdfConverter();
                var file = htmlToPdf.GeneratePdf(pdfHtml, null);
                using (var fileStream = new FileStream(filePathServer, FileMode.Create, FileAccess.Write))
                {
                    fileStream.Write(file, 0, file.Length);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
            return null;
        }
         


        public ActionResult HashGuid(string id)
        {
            return Content(EncryptionHelper.GetHash(id));
        }
        public ActionResult TestYahoo()
        {

            var message = new MailMessage();
            //from, to, reply to
            message.From = new MailAddress("ppnsports.com@gmail.com", "Sunil PPN");
            message.To.Add(new MailAddress("mesu_me@yahoo.com", "Sunil Paudel"));


            //content
            message.Subject = "Hello Test";
            message.Body = "<p>Do not reply to this message. Your message will not be received.</p> <p>Hi ,</p> <p>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; You have been invited to the &nbsp;&quot;11U SC Blue- Buchan&quot; on &nbsp;08-07-2016 9:00 AM - 10:00 AM (Eastern Standard Time).</p> <p>To join the event, please click <a href='http://ppnsports.com/WEB/JoinEvent?confirm=&amp;guid=00B7909B-F396-4A14-8CF6-0756F766ED38&amp;&amp;iid=5953'>here</a>.</p> <p>Note: Testing this system want to see if all the parents receive the notifications from the system.</p> <p>Kelly Ahrens</p> <p>Stars and Stripes Sports</p> <p>&nbsp;</p> <p>&nbsp;</p> <p>Don&#39;t want to receive email from us? <a href='http://ppnsports.com/Unsubscribe?id=JzjO5ZlVR6R/BiKLPvzTGCYtn6HJMSsdn3L/AMqFnePwqwMWxUpMh3SQWRt9O7LEP9QvBuDFfBLf6NBfLbUTRDmkMmoZOfvcWWBbde1+N9c='>Unsubscribe</a></p> <p>&nbsp;</p> <p>&nbsp;</p>";
            message.IsBodyHtml = true;

            //send email
            using (var smtpClient = new SmtpClient())
            {
                smtpClient.Host = "smtp.gmail.com";
                smtpClient.Port = 587;
                smtpClient.EnableSsl = true;

                smtpClient.Credentials = new NetworkCredential("ppnsports.com@gmail.com", "2014radiant!3");
                smtpClient.Send(message);
            }
            return null;
        }

        public ActionResult KendoTest()
        {
            // DTSTART:20160725T080000Z\r\nDTEND:20160824T090000Z\r\nRRULE:FREQ=WEEKLY;UNTIL=20160727T235959Z;BYDAY=SU,WE
            var today = DateTime.Now.Date;
            var start = new DateTime(2016, 7, 25, 8, 0, 0);
            var end = new DateTime(2016, 7, 25, 9, 0, 0);
            var alldates = _recurrenceParseProvider.GetOccurrenceDates(start, end, "FREQ=WEEKLY;UNTIL=20160827T235959Z;BYDAY=SU,WE");
            //var eventLastDate = _recurrenceParseProvider.GetEndDateOfLastOccurrence(start, end, "FREQ=DAILY;UNTIL=20160828T130000Z");

          //  return null;
            // Create a few recurring events using Kendo Web Scheduler and use the recurrence rules
            var pat = new[]
            {
               "FREQ=WEEKLY;INTERVAL=1;UNTIL=20160827T235959Z;BYDAY=SU,WE", "FREQ=DAILY;INTERVAL=5","FREQ=DAILY;UNTIL=20160828T130000Z", "FREQ=DAILY;INTERVAL=3;UNTIL=20140227T130000Z", "FREQ=DAILY;INTERVAL=3;COUNT=4",  "FREQ=WEEKLY;BYDAY=WE", "FREQ=WEEKLY;COUNT=5;BYDAY=TU,WE",
                "FREQ=WEEKLY;INTERVAL=4;COUNT=5;BYDAY=WE,TH,SA", "FREQ=WEEKLY;INTERVAL=3;UNTIL=20140331T090000Z;BYDAY=WE,TH,SA", "FREQ=MONTHLY;BYMONTHDAY=13", "FREQ=MONTHLY;COUNT=7;BYDAY=1FR", "FREQ=MONTHLY;UNTIL=20150212T130000Z;BYDAY=SU,SA;BYSETPOS=-1",
                "FREQ=YEARLY;BYMONTH=12;BYMONTHDAY=25", "FREQ=YEARLY;COUNT=3;BYMONTH=2;BYMONTHDAY=28", "FREQ=YEARLY;UNTIL=20200306T130000Z;BYMONTH=8;BYDAY=3WE"
            };

            // Now figure out which events will trigger in the next week - server side only - using Kendo.Web.UI.dll RecurrenceRule class.
            foreach (var expr in pat)
            {

                //start=Event Start Date
                //end = Event End Date
                //expr=RRule
                var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", start, end, expr);
                try
                {
                    RecurrenceRule recRule = null;
                    var b = RecurrenceRule.TryParse(rrule, out recRule);
                    if (recRule == null)
                    {
                        Console.WriteLine("PARSE ERROR: " + expr);
                        continue;
                    }
                    //Check Occurrence 


                    //    recRule.SetEffectiveRange(today, today.AddDays(8));


                    Console.WriteLine(expr);
                    var endDate = recRule.Occurrences.Last();
                    //foreach (var oc in recRule.Occurrences)
                    //{
                    //    var t = oc.ToString("s");
                    //    Console.WriteLine(t);
                    //}
                    Console.WriteLine();
                }
                catch (Exception)
                {
                    Console.WriteLine("PARSE ERROR: " + expr);
                }
            }
            Console.ReadLine();
            return null;
        }

        public string appId = "9u6uc636";
        public string consumerKey = "dj0yJmk9Y215ck9NcWpuTVJyJnM9Y29uc3VtZXJzZWNyZXQmc3Y9MCZ4PTQ1";
        public string consumerSecret = "07128ae4eb00bf0dd85d96b5334e94e2be58e510";
        //ppnsports.com@yahoo.com / Nepal@123
        // GET: api/Random
        public ActionResult  GetWeather()
        {

            var CityName = "Kathmandu,Nepal";
            string urlss = "https://weather-ydn-yql.media.yahoo.com/forecastrss?location=";
            string url = urlss + CityName + "&format=json&u=f";
            JObject jresult;
            using (var client = new HttpClient())
            {
                try
                {

                    var webClient = new WebClient();
                    webClient.Headers.Add(AssembleOAuthHeader());
                    var d = webClient.DownloadString(url);
                    jresult = JObject.Parse(d);
                    var json_jsonstring = Newtonsoft.Json.JsonConvert.SerializeObject(jresult);
                    return View(json_jsonstring);

                }
                catch (System.Net.Http.HttpRequestException httpRequestException)
                {
                    return View($"Error getting weather from Yahoo Weather: {httpRequestException.Message}");
                }


            }


        }

        public string AssembleOAuthHeader()
        {
            return "Authorization: OAuth " +
                   "realm=\"yahooapis.com\"," +
                   "oauth_consumer_key=\"" + consumerKey + "\"," +
                   "oauth_nonce=\"" + Guid.NewGuid() + "\"," +
                   "oauth_signature_method=\"PLAINTEXT\"," +
                   "oauth_timestamp=\"" + ((DateTime.UtcNow.Ticks - new DateTime(1970, 1, 1).Ticks) / (1000 * 10000)) +
                   "\"," +
                   "oauth_version=\"1.0\"," +
                   "oauth_signature=\"" + consumerSecret + "%26\"," +
                   "oauth_callback=\"oob\"";

        }


        public ActionResult Index()
        {
            var ffMpeg = new FFMpegConverter();
            //YahooWeatherHelper.GetWeatherData();

           // Server.MapPath()
           // ffMpeg.GetVideoThumbnail("E:\\1.mp4", "E:\\video_thumbnail2.jpg");


            //             var container = UnityConfig.GetConfiguredContainer();
            //            var scheduler = container.Resolve<IScheduler>();
            //            // define the job and tie it to our HelloJob class
            //// define the job and tie it to our DumbJob class
            //            IJobDetail job = JobBuilder.Create<EventMetaReminderJob>()
            //    .WithIdentity("myJob", "group1") // name "myJob", group "group1"
            //    .UsingJobData("jobSays", "Hello World!")
            //    .UsingJobData("myFloatValue", 3.141f)

            //    .Build();


            //// Trigger the job to run now, and then every 40 seconds
            //ITrigger trigger = TriggerBuilder.Create()
            //  .WithIdentity("myTrigger", "group1")
            //  .StartNow()
            //  .WithSimpleSchedule(x => x
            //      .WithIntervalInSeconds(5)
            //      .RepeatForever())
            //  .Build();

            //scheduler.ScheduleJob(job, trigger);
            // scheduler.Start();




            // var data = _queuedEmailSpService.GetEmails(0, 5, 50);
            //var temp22 = new OrgInvitationModel();
            //temp22.InviteeEmail = "aaa.aa@yahoo.com,aa,aaa.aa.aa@yahoo.com,xx@xxx,xx@@.com";
            //var data2 = _organizationInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == 1050).Select().ToList();
            //var temp = DateTimeFormatInfo.CurrentInfo.GetMonthName(2);
            //var data3 = data2;
            //var data = _organizationInfoService.Query(x => x.IsActive && x.DeletedDate == null && x.OrganizationId == 1050).Select().ToList().Select(x => new SelectModel()
            //{
            //    Id = x.SeasonId,
            //    Value = x.SeasonName,
            //    CustomDesc1 = x.FromToString
            //}).ToList();
            //var index = UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)3);
            //  var model = _organizationInfoService.GetOrgInfo(userID: 25)[0];
            //  var data = _organizationInfoService.GetById(1058);
            //var list = from tz in TimeZoneInfo.GetSystemTimeZones()
            // select new SelectListItem { Value = tz.Id, Text = tz.DisplayName };
            ViewBag.Title = "Home Page";
            return View();
        }

        public ActionResult GetPassword(string id)
        {
            if (!string.IsNullOrEmpty(id))
                return Content(Decrypt(id));
            return View();
            
        }

        public ActionResult GetHash(string id)
        {
            if (!string.IsNullOrEmpty(id))
                return Content(EncryptionHelper.GetHash(id));
            return View();

        }

        public static string Decrypt(string cipherText)
        {
            string EncryptionKey = WebConfigurationManager.AppSettings["EncryptionKey"];
            cipherText = cipherText.Replace(" ", "+");
            byte[] cipherBytes = Convert.FromBase64String(cipherText);
            using (Aes encryptor = Aes.Create())
            {
                Rfc2898DeriveBytes pdb = new Rfc2898DeriveBytes(EncryptionKey, new byte[] { 0x49, 0x76, 0x61, 0x6e, 0x20, 0x4d, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                encryptor.Key = pdb.GetBytes(32);
                encryptor.IV = pdb.GetBytes(16);
                using (MemoryStream ms = new MemoryStream())
                {
                    using (CryptoStream cs = new CryptoStream(ms, encryptor.CreateDecryptor(), CryptoStreamMode.Write))
                    {
                        cs.Write(cipherBytes, 0, cipherBytes.Length);
                        cs.Close();
                    }
                    cipherText = Encoding.Unicode.GetString(ms.ToArray());
                }
            }
            return cipherText;
        }
        public static string Encrypt(string clearText)
        {
            string EncryptionKey = ConfigurationManager.AppSettings["EncryptionKey"];
            byte[] clearBytes = Encoding.Unicode.GetBytes(clearText);
            using (Aes encryptor = Aes.Create())
            {
                Rfc2898DeriveBytes pdb = new Rfc2898DeriveBytes(EncryptionKey, new byte[] { 0x49, 0x76, 0x61, 0x6e, 0x20, 0x4d, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                encryptor.Key = pdb.GetBytes(32);
                encryptor.IV = pdb.GetBytes(16);
                using (MemoryStream ms = new MemoryStream())
                {
                    using (CryptoStream cs = new CryptoStream(ms, encryptor.CreateEncryptor(), CryptoStreamMode.Write))
                    {
                        cs.Write(clearBytes, 0, clearBytes.Length);
                        cs.Close();
                    }
                    clearText = Convert.ToBase64String(ms.ToArray());
                }
            }
            return clearText;
        }

        IAuthenticationManager Authentication
        {
            get { return HttpContext.GetOwinContext().Authentication; }
        }

        [HttpGet]
        public ActionResult Show()
        {
            return View();
        }

        [HttpPost]

       // [ValidateAntiForgeryToken]
        public ActionResult Login(LoginModel model, string returnUrl)
        {
            if (ModelState.IsValid && (model.Email == "admin" || model.Email == "kellyadmin"))
            {
                var cm = Startup.UserManagerFactory();
                var user = cm.FindAsync(model.Email, model.Password);
                if (user.Result != null)
                {
                    var identity = new ClaimsIdentity(new[] {
                            new Claim(ClaimTypes.Name, model.Email)
                        },
                        DefaultAuthenticationTypes.ApplicationCookie,
                        ClaimTypes.Name, ClaimTypes.Role);
                    // if you want roles, just add as many as you want here (for loop maybe?)
                    if (model.Email == "admin")
                        identity.AddClaim(new Claim(ClaimTypes.Role, "Admin"));
                    else
                        identity.AddClaim(new Claim(ClaimTypes.Role, "SubAdmin"));
                    // tell OWIN the identity provider, optional
                    // identity.AddClaim(new Claim(IdentityProvider, "Simplest Auth"));
                    Authentication.SignIn(new AuthenticationProperties
                    {
                        IsPersistent = true
                    }, identity);

                    if (!string.IsNullOrEmpty(returnUrl))
                        return Redirect(returnUrl);

                    return RedirectToAction("index", "home");
                }
                ModelState.AddModelError("", "Invalid username or password.");
            }
            return View(model);
        }

        [HttpGet]
        public ActionResult Logout()
        {
            Authentication.SignOut(DefaultAuthenticationTypes.ApplicationCookie);
            return RedirectToAction("login");
        }

        public ActionResult Login()
        {
            return View();
        }

        public ActionResult ExcelToSql()
        {
            return View();

        }
        [HttpPost]
        public ActionResult ExcelToSql(HttpPostedFileBase file)
        {
            var importNumber = 1;
            var ds = new DataSet();
            var httpPostedFileBase = Request.Files["file"];
            if (httpPostedFileBase == null || httpPostedFileBase.ContentLength <= 0) return View();

            var postedFileBase = Request.Files["file"];
            if (postedFileBase != null)
            {
                var fileExtension = Path.GetExtension(postedFileBase.FileName);

                if (fileExtension == ".xls" || fileExtension == ".xlsx")
                {
                    var fileLocation = Server.MapPath("~/Content/temp/") + DateTime.Now.ToString("yyyy-dd-M--HH-mm-ss") + postedFileBase.FileName;
                    if (System.IO.File.Exists(fileLocation))
                    {
                        System.IO.File.Delete(fileLocation);
                    }
                    postedFileBase.SaveAs(fileLocation);
                    var excelConnectionString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + fileLocation + ";Extended Properties=\"Excel 12.0;HDR=Yes;IMEX=2\"";
                    //connection String for xls file format.
                    switch (fileExtension)
                    {
                        case ".xls":
                            excelConnectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=" + fileLocation + ";Extended Properties=\"Excel 8.0;HDR=Yes;IMEX=2\"";
                            break;
                        case ".xlsx":
                            excelConnectionString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + fileLocation + ";Extended Properties=\"Excel 12.0;HDR=Yes;IMEX=2\"";
                            break;
                    }
                    //Create Connection to Excel work book and add oledb namespace
                    var excelConnection = new OleDbConnection(excelConnectionString);
                    excelConnection.Open();
                    var dt = excelConnection.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, null);
                    if (dt == null)
                    {
                        return null;
                    }
                    var excelSheets = new String[dt.Rows.Count];
                    var t = 0;
                    //excel data saves in temp file here.
                    foreach (DataRow row in dt.Rows)
                    {
                        excelSheets[t] = row["TABLE_NAME"].ToString();
                        t++;
                    }
                    var excelConnection1 = new OleDbConnection(excelConnectionString);

                    var query = string.Format("Select * from [{0}]", excelSheets[0]);
                    using (var dataAdapter = new OleDbDataAdapter(query, excelConnection1))
                    {
                        dataAdapter.Fill(ds);
                    }
                }
                if (fileExtension != null && fileExtension.ToLower().Equals(".xml"))
                {
                    var fileBase = Request.Files["FileUpload"];
                    if (fileBase != null)
                    {
                        var fileLocation = Server.MapPath("~/Content/") + fileBase.FileName;
                        if (System.IO.File.Exists(fileLocation))
                        {
                            System.IO.File.Delete(fileLocation);
                        }
                        fileBase.SaveAs(fileLocation);
                        var xmlreader = new XmlTextReader(fileLocation);
                        // DataSet ds = new DataSet();
                        ds.ReadXml(xmlreader);
                        xmlreader.Close();
                    }
                }
            }
            //ImportNumber	PlayerName	UserName	UserEmail	DateOfBirth	Gender	PhoneNumber	JoinDate	GradeYear	PlayerGrade	ImportedFlag
            var conn = ConfigurationManager.ConnectionStrings["PPNContext"].ConnectionString;
            var con = new SqlConnection(conn);
            try
            {
                using (var cmd = new SqlCommand("SELECT MAX(ImportNumber) FROM PlayerImport", con))
                {
                    con.Open();
                    var maxnumber = (int?)cmd.ExecuteScalar() ?? 0;
                    importNumber = Convert.ToInt32(maxnumber) + 1;
                    con.Close();
                }
            }
            catch (Exception)
            {
                importNumber = 1;
                con.Close();
            }
           
            for (var i = 0; i < ds.Tables[0].Rows.Count; i++)
            {
                var FirstName = ds.Tables[0].Rows[i][2];
                if (FirstName == null || FirstName.ToString().Length < 1)
                    continue;
                var dob = "";
                DateTime dobparse;
                if (DateTime.TryParse(ds.Tables[0].Rows[i][1].ToString(), out dobparse))
                {
                    dob = dobparse.ToShortDateString();
                }
                //int? tempseasonId = ds.Tables[0].Rows[i][8]==null? null : Convert.ToInt32( ds.Tables[0].Rows[i][8];
                //int? tempseasonId = (string.IsNullOrEmpty(ds.Tables[0].Rows[i][8].ToString())) ? null : Convert.ToInt32( ds.Tables[0].Rows[i][8]);
                //ds.Tables[0].Rows[i][8] = ds.Tables[0].Rows[i][8] == null ? null : ds.Tables[0].Rows[i][8];
                //ds.Tables[0].Rows[i][9] = ds.Tables[0].Rows[i][9] == null ? null : ds.Tables[0].Rows[i][9];
                //ds.Tables[0].Rows[i][7] = ds.Tables[0].Rows[i][7] == null ? null : ds.Tables[0].Rows[i][7];
                string tempOrganizationId = (string.IsNullOrEmpty(ds.Tables[0].Rows[i][7].ToString())) ? "null" : ds.Tables[0].Rows[i][7].ToString();
                string tempSeasonId = (string.IsNullOrEmpty(ds.Tables[0].Rows[i][8].ToString())) ? "null" : ds.Tables[0].Rows[i][8].ToString();
                string tempSportsId = (string.IsNullOrEmpty(ds.Tables[0].Rows[i][9].ToString())) ? "null" : ds.Tables[0].Rows[i][9].ToString();
                var query = "Insert into PlayerImport(SerialNumber, ImportNumber,FirstName,LastName,PlayerEmail,DateOfBirth,Gender,PhoneNumber,"+
                            "PlayerPositionName,SeasonId,SportsId,organizationId,ImportDate) Values"+
                    "(" + ds.Tables[0].Rows[i][0] + "," + importNumber + ",'" + ds.Tables[0].Rows[i][2] + "','" + ds.Tables[0].Rows[i][3] + "','" + ds.Tables[0].Rows[i][4] + 
                    "','" + dob + "','M','" + ds.Tables[0].Rows[i][6] + "','" + ds.Tables[0].Rows[i][10] + "',"
                    + tempSeasonId + "," + tempSportsId + ","
                    + tempOrganizationId + ",'" + DateTime.UtcNow + "')";
                con.Open();
                var cmd = new SqlCommand(query, con);
                try
                {
                    cmd.ExecuteNonQuery();
                    con.Close();
                }
                catch (Exception ex)
                {
                    con.Close();
                    ErrorSignal.FromCurrentContext().Raise(ex);
                }

            }
            ViewBag.ImportNumber = importNumber;
            ViewBag.Message = "Success";
            return View();
        }

    }
}
