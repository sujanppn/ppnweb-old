using PPN.Entities.Models.Organization;
using PPN.Entities.Models.Survey;
using PPN.Entities.StoredProcedures.Models.Survey;
using PPN.Service.Survey;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Roles = "Admin, SubAdmin")]
    public class SurveyController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly ISurveyService _surveyService;
        private readonly ISurveyQuestionService _surveyQuestionService;
        private readonly ISurveyQuestionTypeService _surveyQuestionTypeService;
        private readonly IUserSurveyAnsService _userSurveyAnsService;
        private readonly ISurveyQuestionOptionService _surveyQuestionOptionService;


        public SurveyController(IUnitOfWorkAsync unitOfWorkAsync, ISurveyService surveyService, ISurveyQuestionService surveyQuestionService,
            IUserSurveyAnsService userSurveyAnsService, ISurveyQuestionTypeService surveyQuestionTypeService, IOrganizationInfoService organizationInfoService, ISurveyQuestionOptionService surveyQuestionOptionService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _surveyService = surveyService;
            _surveyQuestionService = surveyQuestionService;
            _surveyQuestionTypeService = surveyQuestionTypeService;
            _organizationInfoService = organizationInfoService;
            _surveyQuestionOptionService = surveyQuestionOptionService;
            _userSurveyAnsService = userSurveyAnsService;
        }

        public ActionResult Index()
        {
            return RedirectToAction("SurveyList");
        }
        //
        // GET: /Admin/Survey/
        public ActionResult SurveyList()
        {
            var data = _surveyService.GetSurveyListAdminSide();
            return View(data);
        }


        //Copy Survey
        public ActionResult CopySurvey()
        {
            IEnumerable<Survey> survey = _surveyService.Queryable().Where(x=>x.DeletedDate == null).ToList();
            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().Where(x=>x.DeletedDate == null).ToList();
            ViewBag.SurveyId = new SelectList(survey, "SurveyId", "SurveyName");
            ViewBag.OrganizationId = new SelectList(organizationInfo, "OrganizationId", "OrganizationName");
            return View();
        }

        [HttpPost]
        public ActionResult CopySurvey(SurveyCopyViewModel model)
        {
            IEnumerable<Survey> survey = _surveyService.Queryable().Where(x => x.DeletedDate == null).ToList();
            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().Where(x => x.DeletedDate == null).ToList();
            
            string msgType = string.Empty, msgText = string.Empty;

            ViewBag.SurveyId = new SelectList(survey, "SurveyId", "SurveyName", model.SurveyId);
            ViewBag.OrganizationId = new SelectList(organizationInfo, "OrganizationId", "OrganizationName", model.SurveyId);

            _surveyService.SurveyCopy(model, ref msgType, ref msgText);

            if (msgType == "OK")
            {
                return RedirectToAction("SurveyList");
            }
            else
            {
                return View(model);

            }


        }
        public ActionResult AddSurvey()
        {

            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().ToList();
            ViewBag.OrganizationId = new SelectList(organizationInfo, "OrganizationId", "OrganizationName");
            return View();
        }


        [HttpPost]
        public ActionResult AddSurvey(Survey model)
        {

            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().ToList();
            ViewBag.OrganizationId = new SelectList(organizationInfo, "SportsId", "SportsName", model.OrganizationId);


            if (ModelState.IsValid)
            {
                if (model.IsActive == null)
                    model.IsActive = false;
                model.CreatedDate = DateTime.UtcNow;
                _surveyService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyList");
            }


            return View(model);
        }

        public ActionResult EditSurvey(int id = 0)
        {
            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().ToList();

            var data = _surveyService.Find(id);
            ViewBag.OrganizationId = new SelectList(organizationInfo, "OrganizationId", "OrganizationName", data.OrganizationId);

            if (data == null)
                return RedirectToAction("SurveyList");


            return View(data);
        }

        [HttpPost]
        public ActionResult EditSurvey(Survey model)
        {
            IEnumerable<OrganizationInfo> organizationInfo = _organizationInfoService.Queryable().ToList();
            ViewBag.OrganizationId = new SelectList(organizationInfo, "OrganizationId", "OrganizationName", model.OrganizationId);


            if (ModelState.IsValid)
            {

                model.UpdatedDate = DateTime.UtcNow;
                _surveyService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyList");
            }

            return View(model);
        }

        public ActionResult DeleteSurvey(int id)
        {
            var data = _surveyService.Find(id);

            if (data == null)
                return RedirectToAction("SurveyList");

            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _surveyService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("SurveyList");
            }
            return View(data);
        }

        #region SurveyQuestions
        public ActionResult SurveyQuestionsList([Bind(Prefix = "id")]int SurveyId, bool allowEdit = true)
        {
            var survey = _surveyService.Query()
                .Include(x => x.OrganizationInfo)
                // .Include(x => x.SurveyQuestions)
                .Include(x => x.SurveyQuestions.Select(c => c.QuestionType))
                .Select()
                .Where(x => x.SurveyId == SurveyId)
                .SingleOrDefault();


            if (survey != null)
            {
                ViewBag.AllowEdit = allowEdit;
                return View(survey);
            }
            return RedirectToAction("SurveyList");
        }

        [HttpGet]
        public ActionResult AddSurveyQuestions(int SurveyId = 0)
        {
            if (SurveyId == 0)
            { 
             return RedirectToAction("SurveyList");
            }
            IEnumerable<QuestionType> QuestionTypes = _surveyQuestionTypeService.Queryable().Where(x=> x.IsFunctional == true).ToList();
            ViewBag.QuestionTypeId = new SelectList(QuestionTypes, "QuestionTypeId", "QuestionTypeName");
            SurveyQuestion sq = new SurveyQuestion();

            var surveyQuestions = _surveyQuestionService.Queryable().Where(x => x.SurveyId == SurveyId && x.DeletedDate == null).ToList();

            if (surveyQuestions.Count>0)
            {
                sq.QuestionNumber = surveyQuestions.Max(x => x.QuestionNumber) + 1;
                sq.PageNumber = surveyQuestions.Max(x => x.PageNumber);
            }
            else
            {
                sq.QuestionNumber = 1;
                sq.PageNumber = 1;
            }
            return View(sq);
        }

        [HttpPost]
        public ActionResult AddSurveyQuestions(SurveyQuestion model)
        {
           

            IEnumerable<QuestionType> QuestionTypeId = _surveyQuestionTypeService.Queryable().ToList();
            ViewBag.QuestionTypeId = new SelectList(QuestionTypeId, "QuestionTypeId", "QuestionTypeName", model.QuestionTypeId);

            model.CreatedDate = DateTime.UtcNow;
            if (model.SurveyId == 0 || model.SurveyId == null)
            {
                ViewBag.SurveyIdNotValidMsg = "Survey id not valied.";
                return View(model);
            }


            if (ModelState.IsValid)
            {
                _surveyQuestionService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyQuestionsList", new { id = model.SurveyId });
            }

            return View(model);
        }

        public ActionResult EditSurveyQuestions(int id = 0, bool allowEdit = false)
        {
            var data = _surveyQuestionService.Find(id);
            ViewBag.AllowEdit = allowEdit;

            IEnumerable<QuestionType> QuestionTypeId = _surveyQuestionTypeService.Queryable().Where(x => x.IsFunctional == true).ToList();
            ViewBag.QuestionTypeId = new SelectList(QuestionTypeId, "QuestionTypeId", "QuestionTypeName", data.QuestionTypeId);

            return View(data);
        }

        [HttpPost]
        public ActionResult EditSurveyQuestions(SurveyQuestion model)
        {
            IEnumerable<QuestionType> QuestionTypeId = _surveyQuestionTypeService.Queryable().ToList();
            ViewBag.QuestionTypeId = new SelectList(QuestionTypeId, "QuestionTypeId", "QuestionTypeName", model.QuestionTypeId);


            if (ModelState.IsValid)
            {

                model.UpdatedDate = DateTime.UtcNow;
                _surveyQuestionService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyQuestionsList", new { id = model.SurveyId });
            }

            return View(model);
        }


        public ActionResult DeleteSurveyQuestions(int id = 0)
        {
            var data = _surveyQuestionService.Find(id);

            var isQuestionAlreadyUsedInAnswer = _userSurveyAnsService.Query(x => x.QuestionId == id).Select().Where(x=> x.DeletedDate == null).ToList();
            if (isQuestionAlreadyUsedInAnswer.Any())
            {
                return RedirectToAction("SurveyQuestionsList", new { id = data.SurveyId });
            }
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _surveyQuestionService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SurveyQuestionsList", new { id = data.SurveyId });
            }
            catch (Exception ex)
            {
                return RedirectToAction("SurveyQuestionsList", new { id = data.SurveyId });
            }
            return View(data);
        }
        #endregion

        #region QuestionOptions

        public ActionResult QuestionOptionsList([Bind(Prefix = "id")]int QuestionId, bool allowEdit = true)
        {
            var Questions = _surveyQuestionService.Query()
                       .Include(x => x.QuestionOptions).Select()
                       .Where(x => x.QuestionId == QuestionId)
                       .FirstOrDefault();

            ViewBag.AllowEdit = allowEdit;
            return View(Questions);
        }


        public ActionResult AddSurveyQuestionOptions(int QuestionId)
        {

            return View();
        }

        [HttpPost]
        public ActionResult AddSurveyQuestionOptions(QuestionOption model)
        {
            

            model.CreatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _surveyQuestionOptionService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("QuestionOptionsList", new { id = model.QuestionId });
            }

            return View(model);
        }

        public ActionResult EditQuestionOptions(int id = 0)
        {
            var data = _surveyQuestionOptionService.Find(id);

           

            return View(data);
        }

        [HttpPost]
        public ActionResult EditQuestionOptions(QuestionOption model)
        {
            

            if (ModelState.IsValid)
            {

                model.UpdatedDate = DateTime.UtcNow;
                _surveyQuestionOptionService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("QuestionOptionsList", new { id = model.QuestionId });
            }

            return View(model);
        }


        public ActionResult DeleteQuestionOptions(int id = 0)
        {
            var data = _surveyQuestionOptionService.Find(id);

            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _surveyQuestionOptionService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("QuestionOptionsList", new { id = data.QuestionId });
            }
            catch (Exception ex)
            {
                return RedirectToAction("QuestionOptionsList", new { id = data.QuestionId });
            }
            return View(data);
        }
        #endregion
    }
}