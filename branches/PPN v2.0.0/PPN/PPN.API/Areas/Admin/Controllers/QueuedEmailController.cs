using PPN.Service.Notification;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using PPN.API.Models.Kendoui;
using PPN.API.Models.Messages;
using PPN.Entities.Models.Notification;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "Admin")]
    public partial class QueuedEmailController : Controller
    {
        private readonly IQueuedEmailService _queuedEmailService;

        private readonly IUnitOfWorkAsync _unitOfWork;
        public QueuedEmailController(IQueuedEmailService queuedEmailService,IUnitOfWorkAsync unitOfWorkAsync)
        {
            this._queuedEmailService = queuedEmailService;
            _unitOfWork = unitOfWorkAsync;

        }

        public ActionResult Index()
        {
            return RedirectToAction("List");
        }

        public ActionResult List()
        {
          
            var model = new QueuedEmailListModel
            {
                //default value
                SearchMaxSentTries = 10
            };
            return View(model);
        }

        [HttpPost]
        public ActionResult QueuedEmailList(DataSourceRequest command, QueuedEmailListModel model)
        {


            DateTime? startDateValue = model.SearchStartDate;

            DateTime? endDateValue = null;
            if (model.SearchEndDate.HasValue)
                endDateValue = Convert.ToDateTime(model.SearchEndDate).AddDays(1);

            var queuedEmails = _queuedEmailService.SearchEmails(model.SearchFromEmail, model.SearchToEmail,
                startDateValue, endDateValue,
                model.SearchLoadNotSent, model.SearchMaxSentTries, true,
                command.Page - 1, command.PageSize,null,null,model.SearchSubject,model.SearchBody);
            var gridModel = new DataSourceResult
            {
                Data = queuedEmails,
                Total = queuedEmails.TotalCount
            };
            return new JsonResult
            {
                Data = gridModel
            };
        }

        [HttpPost, ActionName("List")]
        [FormValueRequired("go-to-email-by-number")]
        public ActionResult GoToEmailByNumber(QueuedEmailListModel model)
        {
            var queuedEmail = _queuedEmailService.GetQueuedEmailById(model.GoDirectlyToNumber);
            if (queuedEmail == null)
                return List();

            return RedirectToAction("Edit", "QueuedEmail", new { id = queuedEmail.Id });
        }

        public ActionResult Edit(int id)
        {
           

            var email = _queuedEmailService.GetQueuedEmailById(id);
            if (email == null)
                //No email found with the specified id
                return RedirectToAction("List");

            //var model = email.ToModel();
            //model.CreatedOn = _dateTimeHelper.ConvertToUserTime(email.CreatedOnUtc, DateTimeKind.Utc);
            //if (email.SentOnUtc.HasValue)
            //    model.SentOn = _dateTimeHelper.ConvertToUserTime(email.SentOnUtc.Value, DateTimeKind.Utc);
            return View(email);
        }

        [ValidateInput(false)]
        [HttpPost, ActionName("Edit")]
        [ParameterBasedOnFormName("save-continue", "continueEditing")]
        [FormValueRequired("save", "save-continue")]
        public ActionResult Edit(QueuedEmail model, bool continueEditing)
        {


            var email = _queuedEmailService.GetQueuedEmailById(model.Id);
            if (email == null)
                //No email found with the specified id
                return RedirectToAction("List");

            if (ModelState.IsValid)
            {
                //email.AttachmentFileName = model.AttachmentFileName;
                //email.AttachmentFilePath = model.AttachmentFilePath;
                email.Bcc = model.Bcc;
                email.Body = model.Body;
                email.CC = model.CC;
                //email.EmailAccountId = model.EmailAccountId;
                email.From = model.From;
                email.FromName = model.FromName;
                email.Priority = model.Priority;
                email.ReplyTo = model.ReplyTo;
                email.ReplyToName = model.ReplyToName;
                //email.SentOnUtc = model.SentOnUtc = model.SentOnUtc;
                email.SentTries = model.SentTries;
                email.Subject = model.Subject;
                email.To = model.To;
                email.ToName = model.ToName;

                _queuedEmailService.UpdateQueuedEmail(email);
                _unitOfWork.SaveChanges();
                return continueEditing ? RedirectToAction("Edit", new { id = model.Id }) : RedirectToAction("List");
            }
            return View(model);
        }

        [HttpPost, ActionName("Edit"), FormValueRequired("requeue")]
        public ActionResult Requeue(QueuedEmailModel queuedEmailModel)
        {
          

            var queuedEmail = _queuedEmailService.GetQueuedEmailById(queuedEmailModel.Id);
            if (queuedEmail == null)
                //No email found with the specified id
                return RedirectToAction("List");

            var requeuedEmail = new QueuedEmail
            {
                Priority = queuedEmail.Priority,
                From = queuedEmail.From,
                FromName = queuedEmail.FromName,
                To = queuedEmail.To,
                ToName = queuedEmail.ToName,
                ReplyTo = queuedEmail.ReplyTo,
                ReplyToName = queuedEmail.ReplyToName,
                CC = queuedEmail.CC,
                Bcc = queuedEmail.Bcc,
                Subject = queuedEmail.Subject,
                Body = queuedEmail.Body,
                AttachmentFilePath = queuedEmail.AttachmentFilePath,
                AttachmentFileName = queuedEmail.AttachmentFileName,
                CreatedOnUtc = DateTime.UtcNow,
                EmailAccountId = queuedEmail.EmailAccountId
            };
            _queuedEmailService.InsertQueuedEmail(requeuedEmail);
            _unitOfWork.SaveChangesAsync();
           
            return RedirectToAction("Edit", new { id = requeuedEmail.Id });
        }

        [HttpPost]
        public ActionResult Delete(int id)
        {
          

            var email = _queuedEmailService.GetQueuedEmailById(id);
            if (email == null)
                //No email found with the specified id
                return RedirectToAction("List");

            _queuedEmailService.DeleteQueuedEmail(email);
            _unitOfWork.SaveChangesAsync();
          
            return RedirectToAction("List");
        }

        [HttpPost]
        public ActionResult DeleteSelected(ICollection<int> selectedIds)
        {
            if (selectedIds != null)
            {
                var queuedEmails = _queuedEmailService.GetQueuedEmailsByIds(selectedIds.ToArray());
                foreach (var queuedEmail in queuedEmails)
                    _queuedEmailService.DeleteQueuedEmail(queuedEmail);
                _unitOfWork.SaveChangesAsync();
            }

            return Json(new { Result = true });
        }

        [HttpPost, ActionName("List")]
        [FormValueRequired("delete-all")]
        public ActionResult DeleteAll()
        {

            var data = _queuedEmailService.Queryable().Where(x => x.SentOnUtc == null).ToList();
            foreach (var item in data)
            {
                _queuedEmailService.Delete(item);
            }
            //_queuedEmailService.DeleteAllEmails();
            //_queuedEmailService.DeleteAllEmails();
            _unitOfWork.SaveChangesAsync();
            return RedirectToAction("List");
        }

    }
}