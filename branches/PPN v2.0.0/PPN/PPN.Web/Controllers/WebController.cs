using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Mvc;
using Newtonsoft.Json;
using PPN.Web.Models;

namespace PPN.Web.Controllers
{
    public class WebController : BaseController
    {
        public async Task<ActionResult> Index(string id)
        {
            if (string.IsNullOrEmpty(id) || id == "home")
                return View("Home");

            ViewBag.OrgName = id;
            string apiUrl = WebConfigurationManager.AppSettings["apiBaseURL"] + "/api/OrgPublic/GetInfo/" + id;
            using (HttpClient client = new HttpClient())
            {
                client.BaseAddress = new Uri(apiUrl);
                client.DefaultRequestHeaders.Accept.Clear();
                client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
                var response = await client.GetAsync(apiUrl);
                if (response.IsSuccessStatusCode)
                {
                    var data = await response.Content.ReadAsStringAsync();
                    dynamic temp = JsonConvert.DeserializeObject(data);
                    var v2 = JsonConvert.SerializeObject(temp.Data);
                    OrganizationInfoModel table = JsonConvert.DeserializeObject<OrganizationInfoModel>(v2);
                    return View("OrganizationProfile", table);
                }
            }
            return View("Error404");
            // return View("Error");
            // return View("OrganizationProfile", new OrganizationInfoModel());
        }

        public ActionResult Home()
        {
            var url = "";
            if (Request.RawUrl != null)
            {
                url = Request.RawUrl;
            }

            if (url.Contains("forgotpassword") || url.Contains("resendverificationLink"))
                return View("Index");
            return View();
        }
        public ActionResult PressRelease()
        {
            return View();

        }
        public ActionResult HomeV2()
        {
            var url = "";
            if (Request.RawUrl != null)
            {
                url = Request.RawUrl;
            }

            if (url.Contains("forgotpassword") || url.Contains("resendverificationLink"))
                return View("Index");
            return View();
        }

        public ActionResult Account()
        {
            return View();
        }


        public ActionResult BecomeAMember()
        {
            return View();
        }

        public ActionResult ActivateAccount()
        {

            return View(RouteData.Values["Id"]);
        }


        public ActionResult Invite()
        {
            return View();
        }

        public ActionResult Login()
        {
            return View();
        }


        public async Task<ActionResult> JoinEvent(double? iid)
        {
            string apiUrl = WebConfigurationManager.AppSettings["apiBaseURL"] + "/api/OrgPublic/GetInfoByEventId/" + iid;
            using (HttpClient client = new HttpClient())
            {
                client.BaseAddress = new Uri(apiUrl);
                client.DefaultRequestHeaders.Accept.Clear();
                client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
                HttpResponseMessage response = await client.GetAsync(apiUrl);
                if (response.IsSuccessStatusCode)
                {
                    var data = await response.Content.ReadAsStringAsync();
                    dynamic temp = JsonConvert.DeserializeObject(data);
                    var v2 = JsonConvert.SerializeObject(temp.Data);
                    EventWithOrganizationInfoModel table = JsonConvert.DeserializeObject<EventWithOrganizationInfoModel>(v2);
                    return View(table);

                }
                return Content(response.IsSuccessStatusCode.ToString());
            }
            // $http.get(apiURL + '/OrgPublic/GetInfoByEventId/' + id).then(function (data) {
            //return View();
        }
        public ActionResult PrivateLogin()
        {

            return View();

        }

        public ActionResult ParentRequestLand()
        {
            return View();
        }

        public ActionResult DemoLogIn()
        {
            return View();
        }

        public ActionResult PPNWidgets()
        {
            return View();
        }
        public ActionResult Unsubscribe(string id)
        {
            ViewBag.emailCode = id;
            return View();

        }


        public ActionResult AppLogIn()
        {
            return View();
        }

        public ActionResult Register()
        {
            return View();
        }

        public ActionResult TermsAndConditions()
        {
            return View();
        }

        public ActionResult PlayerProfile(string id)
        {
            return View("PlayerProfile");
        }

        public ActionResult CoachProfile(string id)
        {
            return View("CoachProfile");
        }

        public async Task<ActionResult> LeagueStandings(string id)
        {
            if (string.IsNullOrEmpty(id) || id == "home")
                return View("Home");

            string apiUrl = WebConfigurationManager.AppSettings["apiBaseURL"] + "/api/OrgPublic/GetInfo/" + id;
            using (HttpClient client = new HttpClient())
            {
                client.BaseAddress = new Uri(apiUrl);
                client.DefaultRequestHeaders.Accept.Clear();
                client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
                var response = await client.GetAsync(apiUrl);
                if (response.IsSuccessStatusCode)
                {
                    var data = await response.Content.ReadAsStringAsync();
                    dynamic temp = JsonConvert.DeserializeObject(data);
                    var v2 = JsonConvert.SerializeObject(temp.Data);
                    OrganizationInfoModel table = JsonConvert.DeserializeObject<OrganizationInfoModel>(v2);
                    ViewBag.OrgName = table.OrganizationName;
                    ViewBag.OrgCode = table.OrganizationCode;

                    return View("LeagueStandings", table);
                }
            }
            return View("Error404");
        }

        public string MobileView(int id = 0)
        {
            var token = Request.Headers["Authorization"];
            var userTypeName = Request.Headers["UserTypeNameMV"];
            var coachRole = Request.Headers["CoachRole"];

            var userTimeZoneOffSet = Request.Headers["MVTimeZoneOffSet"];

            var eventStartDate = Request.Headers["StartDate"];
            var eventEndDate = Request.Headers["EndDate"];

            var orgId = Request.Headers["OrganizationId"];

            var sportsId = Request.Headers["SportsId"];
            var orgName = Request.Headers["OrganizationName"];
            var orgLogo = Request.Headers["OrganizationLogo"];
            var seasonName = Request.Headers["SeasonName"];


            ViewBag.OrgName = orgName;
            ViewBag.OrgLogo = orgLogo;
            ViewBag.SeasonName = seasonName;


            ViewBag.UserTimeZoneOffSet = userTimeZoneOffSet;
            ViewBag.EventStartDate = eventStartDate;
            ViewBag.EventEndDate = eventEndDate;

            ViewBag.Token = token;
            ViewBag.UserType = userTypeName;
            ViewBag.CoachRole = coachRole;
            ViewBag.OrganizationId = orgId;
            ViewBag.SportsId = sportsId;

            ViewBag.eventMetaId = id;
            var data = RenderPartialViewToString("MobileView");

            return data;
        }


        public string MobileViewV2(int id = 0)
        {
            var token = Request.Headers["Authorization"];
            var userTypeName = Request.Headers["UserTypeNameMV"];
            var coachRole = Request.Headers["CoachRole"];

            var userTimeZoneOffSet = Request.Headers["MVTimeZoneOffSet"];

            var eventStartDate = Request.Headers["StartDate"];
            var eventEndDate = Request.Headers["EndDate"];

            var orgId = Request.Headers["OrganizationId"];

            var sportsId = Request.Headers["SportsId"];
            if(string.IsNullOrEmpty(sportsId))
            {
                if (!string.IsNullOrEmpty(Request.Headers["SelectedSportsId"]))
                    sportsId = Request.Headers["SelectedSportsId"];
            }
            var orgName = Request.Headers["OrganizationName"];
            var orgLogo = Request.Headers["OrganizationLogo"];
            var seasonName = Request.Headers["SeasonName"];


            ViewBag.OrgName = orgName;
            ViewBag.OrgLogo = orgLogo;
            ViewBag.SeasonName = seasonName;


            ViewBag.UserTimeZoneOffSet = userTimeZoneOffSet;
            ViewBag.EventStartDate = eventStartDate;
            ViewBag.EventEndDate = eventEndDate;

            ViewBag.Token = token;
            ViewBag.UserType = userTypeName;
            ViewBag.CoachRole = coachRole;
            ViewBag.OrganizationId = orgId;
            ViewBag.SportsId = sportsId;

            ViewBag.eventMetaId = id;
            var data = RenderPartialViewToString("MobileViewV2");

            return data;
        }


        //  [OutputCache(Duration = 5000, VaryByParam = "id")]  
        public ActionResult MobileViewStr(int id = 0)
        {
            var token = Request.Headers["Authorization"];
            var userTypeName = Request.Headers["UserTypeNameMV"];
            var coachRole = Request.Headers["CoachRole"];

            var userTimeZoneOffSet = Request.Headers["MVTimeZoneOffSet"];

            var eventStartDate = Request.Headers["StartDate"];
            var eventEndDate = Request.Headers["EndDate"];

            var orgId = Request.Headers["OrganizationId"];
            var orgName = Request.Headers["OrganizationName"];
            var orgLogo = Request.Headers["OrganizationLogo"];
            var seasonName = Request.Headers["SeasonName"];
            //var model = new MobileViewRequestModel();
            //model.Token = token;
            //model.UserTypeName = userTypeName;
            //model.CoachRole = coachRole;
            //model.UserTimeZoneOffSet = userTimeZoneOffSet;
            //model.EventStartDate = eventStartDate;
            //model.EventEndDate = eventEndDate;
            //model.OrganizationId = orgId;
            //model.OrgName = orgName;
            //model.OrgLogo = orgLogo;
            //model.SeasonName = seasonName;
            //model.EventMetaId = id.ToString();

            ViewBag.OrgName = orgName;
            ViewBag.OrgLogo = orgLogo;
            ViewBag.SeasonName = seasonName;


            ViewBag.UserTimeZoneOffSet = userTimeZoneOffSet;
            ViewBag.EventStartDate = eventStartDate;
            ViewBag.EventEndDate = eventEndDate;

            ViewBag.Token = token;
            ViewBag.UserType = userTypeName;
            ViewBag.CoachRole = coachRole;
            ViewBag.OrganizationId = orgId;

            ViewBag.eventMetaId = id;

            return View();
        }

        

    }
}