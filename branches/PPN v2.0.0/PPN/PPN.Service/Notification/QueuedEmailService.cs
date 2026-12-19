using System;
using System.Collections.Generic;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Core;
using PPN.Entities.Models.Notification;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Service.Common;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Web;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.Helper;

namespace PPN.Service.Notification
{

    public interface IQueuedEmailSpService
    {
        List<QueuedEmailModel> GetEmails(int id, int sentTries, int size, out int sentFromEmail1, out int sentFromEmail2);
        void UpdateQueuedEmail(ref QueuedEmail_UpdateInput updateInput);
        void SendEmailForReservation(ReservationEmailResponseModel emailResponseModel, string templateName, string templateBody, string bcc = "");
        void SendEmailForLicense(PlayerLicenseEmailResponse emailResponse, string templateName, string templateBody, string bcc = "");
    }
    public class QueuedEmailSpService : IQueuedEmailSpService
    {
        private readonly PPNContextSp _ppnContext;
        private readonly ICommonService _commonService;

        private StoredProc<QueuedEmail_GetInput> queuedEmailget = new StoredProc<QueuedEmail_GetInput>(typeof(QueuedEmailModel), typeof(TotalEmailSentTodayModel)).HasName("[sp.QueuedEmail.Get]");
        private StoredProc<QueuedEmail_UpdateInput> queuedEmailUpdate = new StoredProc<QueuedEmail_UpdateInput>().HasName("[sp.QueuedEmail.Update]");
        private readonly ICommonSystemAndJobService _commonSystemAndJobService;
        public QueuedEmailSpService(ICommonSystemAndJobService commonSystemAndJobService, ICommonService commonService)
        {
            _ppnContext = new PPNContextSp();
            _commonSystemAndJobService = commonSystemAndJobService;
            _commonService = commonService;
        }

        public List<QueuedEmailModel> GetEmails(int id, int sentTries, int size, out int sentFromEmail1, out int sentFromEmail2)
        {
            QueuedEmail_GetInput input = new QueuedEmail_GetInput { Id = id, SentTries = sentTries, PageSize = size };
            var rl = _ppnContext.ExecSp(queuedEmailget, input);
            var result = rl.ToList<QueuedEmailModel>();
            sentFromEmail1 = 0;
            sentFromEmail2 = 0;
            foreach (var item in rl.ToList<TotalEmailSentTodayModel>())
            {
                sentFromEmail1 = item.TotalSendFromEmail1;
                sentFromEmail2 = item.TotalSendFromEmail2;
            }
            return result;
        }

        public void UpdateQueuedEmail(ref QueuedEmail_UpdateInput updateInput)
        {
            int totalreceipients = 1;

            if (updateInput == null)
                throw new ArgumentNullException("queuedEmail");

            if (updateInput.To == "noemail@ppnsports.com" && string.IsNullOrEmpty(updateInput.CC))
                return;

            if (updateInput.To == "noemail@ppnsports.com" && !string.IsNullOrEmpty(updateInput.CC))
            {
                totalreceipients = 0;
                updateInput.To = "no-reply@ppnsports.com";  // If CC is not null, then replace TO field so that parents will get emails
            }
            else if (updateInput.To != "noemail@ppnsports.com" && !string.IsNullOrEmpty(updateInput.To))
            {
                var checkFlagDontSendEmail = _commonService.GetUserBasicInfoUsingEmail(updateInput.To, updateInput.OrganizationId);
                if (checkFlagDontSendEmail != null && checkFlagDontSendEmail.DontSendEmail == true)
                {
                    if (string.IsNullOrEmpty(updateInput.CC))
                    {
                        return;
                    }
                    else
                    {
                        totalreceipients = 0;
                        updateInput.To = "no-reply@ppnsports.com";  // If CC is not null, then replace TO field so that parents will get emails
                    }
                }
            }

            // Removing emails that have DontSendEmail flag set as True from CC 
            if (!string.IsNullOrEmpty(updateInput.CC))
            {
                var sArray = updateInput.CC.Split(';');
                var updatedlist = new List<string>();
                foreach (var item in sArray)
                {
                    updatedlist.Add(item);

                    var checkingDontSendFlag = _commonService.GetUserBasicInfoUsingEmail(item, updateInput.OrganizationId);
                    if (checkingDontSendFlag != null && checkingDontSendFlag.DontSendEmail == true)
                    {
                        updatedlist.Remove(item);
                    }
                }
                updateInput.CC = string.Join(";", updatedlist);
            }

            if (!string.IsNullOrEmpty(updateInput.To))
            {
                var encryptedEmail = EncryptionHelper.Encrypt(updateInput.To);
                encryptedEmail = HttpUtility.UrlEncode(encryptedEmail);
                updateInput.Body = updateInput.Body.Replace("%UnsubEmail%", encryptedEmail);
            }


            if (!string.IsNullOrEmpty(updateInput.CC))
            {
                totalreceipients = updateInput.CC.Count(x => x == '@') + totalreceipients;
            }
            updateInput.TotalRecipients = totalreceipients;

            _ppnContext.ExecSp(queuedEmailUpdate, updateInput);
        }

        public void SendEmailForReservation(ReservationEmailResponseModel reservation, string templateName, string templateBody, string bcc = "")
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName(templateName, reservation.ReservationEmailModel.OrganizationId);

            if (template != null)
            {
                template.Subject = template.Subject.Replace("%APPROVEREJECT%", reservation.ReservationEmailModel.RequestStatus);
                string to = string.Empty, cc = string.Empty, toName = string.Empty;
                if (reservation.ReservationEmailModel.AdminNotification == true &&
                    reservation.ReservationEmailModel.UserNotification == true)
                {
                    to = reservation.ReservationEmailModel.ReservedByEmail;
                    toName = reservation.ReservationEmailModel.ReservedByName;
                    cc = string.Join(";", reservation.ReservationEmailModel.AdminUserIds.Select(a => a.Email.ToString()));
                }
                else if (reservation.ReservationEmailModel.AdminNotification == true &&
                         reservation.ReservationEmailModel.UserNotification == false)
                {
                    var admins = reservation.ReservationEmailModel.AdminUserIds;
                    var orgAdminUserId = admins.FirstOrDefault();
                    if (orgAdminUserId != null)
                    {
                        to = orgAdminUserId.Email;
                        toName = orgAdminUserId.FullName;
                    }
                    cc = string.Join(";", reservation.ReservationEmailModel.AdminUserIds.Where(a => a.Email != to).Select(a => a.Email.ToString()));
                }
                else if (reservation.ReservationEmailModel.AdminNotification == false && reservation.ReservationEmailModel.UserNotification == true)
                {
                    to = reservation.ReservationEmailModel.ReservedByEmail;
                    cc = "";
                }

                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    OrganizationId = reservation.ReservationEmailModel.OrganizationId,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = bcc,
                    CC = cc,
                    To = to,
                    ToName = toName
                };

                this.UpdateQueuedEmail(ref emailToSend);
            }
        }

        public void SendEmailForLicense(PlayerLicenseEmailResponse emailResponse, string templateName, string templateBody, string bcc = "")
        {
            var template = _commonSystemAndJobService.GetMessageTemplateByName(templateName, 0);

            if (template != null)
            {
                template.Subject = template.Subject;
                string to = string.Empty, cc = string.Empty, toName = string.Empty;
                to = emailResponse.UserEmail;
                toName = emailResponse.Username;

                var emailToSend = new QueuedEmail_UpdateInput()
                {
                    ActionType = "ADD",
                    Priority = 20,
                    CreatedOnUtc = DateTime.UtcNow,
                    SentOnUtc = DateTime.UtcNow,
                    Subject = template.Subject,
                    Body = templateBody,
                    EmailAccountId = template.EmailAccountId,
                    From = template.Email,
                    FromName = template.EmailAccountName,
                    Bcc = bcc,
                    CC = cc,
                    To = to,
                    ToName = toName
                };

                this.UpdateQueuedEmail(ref emailToSend);
            }
        }
    }

    public interface IQueuedEmailService : IService<QueuedEmail>
    {
        /// <summary>
        /// Inserts a queued email
        /// </summary>
        /// <param name="queuedEmail">Queued email</param>
        /// <param name="userId"></param>
        /// <param name="organizationId"></param>
        void InsertQueuedEmail(QueuedEmail queuedEmail, int? userId = null, int? organizationId = null, bool? isRegisterVerificationEmail = false, bool? isForgotPasswordEmail = false);

        /// <summary>
        /// Inserts list of queued emails
        /// </summary>
        /// <param name="queuedEmails">Queued emails</param>
        void InsertQueuedEmailRange(IEnumerable<QueuedEmail> queuedEmails);

        /// <summary>
        /// Updates a queued email
        /// </summary>
        /// <param name="queuedEmail">Queued email</param>
        void UpdateQueuedEmail(QueuedEmail queuedEmail);

        /// <summary>
        /// Deleted a queued email
        /// </summary>
        /// <param name="queuedEmail">Queued email</param>
        void DeleteQueuedEmail(QueuedEmail queuedEmail);

        /// <summary>
        /// Gets a queued email by identifier
        /// </summary>
        /// <param name="queuedEmailId">Queued email identifier</param>
        /// <returns>Queued email</returns>
        QueuedEmail GetQueuedEmailById(int queuedEmailId);

        /// <summary>
        /// Get queued emails by identifiers
        /// </summary>
        /// <param name="queuedEmailIds">queued email identifiers</param>
        /// <returns>Queued emails</returns>
        IList<QueuedEmail> GetQueuedEmailsByIds(int[] queuedEmailIds);

        /// <summary>
        /// Search queued emails
        /// </summary>
        /// <param name="fromEmail">From Email</param>
        /// <param name="toEmail">To Email</param>
        /// <param name="createdFromUtc">Created date from (UTC); null to load all records</param>
        /// <param name="createdToUtc">Created date to (UTC); null to load all records</param>
        /// <param name="loadNotSentItemsOnly">A value indicating whether to load only not sent emails</param>
        /// <param name="maxSendTries">Maximum send tries</param>
        /// <param name="loadNewest">A value indicating whether we should sort queued email descending; otherwise, ascending.</param>
        /// <param name="pageIndex">Page index</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="createdBy"></param>
        /// <param name="organizationId"></param>
        /// <returns>Email item collection</returns>
        IPagedList<QueuedEmail> SearchEmails(string fromEmail,
            string toEmail, DateTime? createdFromUtc, DateTime? createdToUtc,
            bool loadNotSentItemsOnly, int maxSendTries,
            bool loadNewest, int pageIndex, int pageSize, int? createdBy = null, int? organizationId = null, string subject = "", string body = "");

        /// <summary>
        /// Delete all queued emails
        /// </summary>
        void DeleteAllEmails();
    }

    public class QueuedEmailService : Service<QueuedEmail>, IQueuedEmailService
    {
        private readonly IRepositoryAsync<QueuedEmail> _repository;
        private readonly ICommonService _commonService;
        public QueuedEmailService(IRepositoryAsync<QueuedEmail> repository, ICommonService commonService)
            : base(repository)
        {
            _repository = repository;
            _commonService = commonService;
        }

        public void InsertQueuedEmail(QueuedEmail queuedEmail, int? userId = null, int? organizationId = null, bool? isRegisterVerificationEmail = false, bool? isForgotPasswordEmail = false)
        {
            int totalreceipients = 1;
            if (organizationId > 0)
                queuedEmail.OrganizationId = organizationId;

            if (queuedEmail == null)
                throw new ArgumentNullException("queuedEmail");
            if (queuedEmail.To == "noemail@ppnsports.com" && string.IsNullOrEmpty(queuedEmail.CC))
                return;
            
            // If email is Register verification email or Forgot Password Reset email, then don't check for any conditions
            // i.e Emails must be send to user
            if (isRegisterVerificationEmail != true && isForgotPasswordEmail!= true)
            {
                if (queuedEmail.To == "noemail@ppnsports.com" && !string.IsNullOrEmpty(queuedEmail.CC))
                {
                    totalreceipients = 0;
                    queuedEmail.To = "no-reply@ppnsports.com";  // If CC is not null, then replace TO field so that parents will get emails
                }
                else if (queuedEmail.To != "noemail@ppnsports.com")
                {
                    var checkFlagDontSendEmail = _commonService.GetUserBasicInfoUsingEmail(queuedEmail.To, queuedEmail.OrganizationId);
                    if (checkFlagDontSendEmail != null && checkFlagDontSendEmail.DontSendEmail == true)
                    {
                        if (string.IsNullOrEmpty(queuedEmail.CC))
                        {
                            return;                             // if DontSendEmail is true, and there is no CC then exit loop
                        }
                        else
                        {
                            totalreceipients = 0;
                            queuedEmail.To = "no-reply@ppnsports.com";  // If CC is not null, then replace TO field so that parents will get emails
                        }
                    }
                }
            }


            // Removing emails that have DontSendEmail flag set as True from CC 
            if (!string.IsNullOrEmpty(queuedEmail.CC))
            {
                var sArray = queuedEmail.CC.Split(';');
                var updatedlist = new List<string>();
                foreach (var item in sArray)
                {
                    updatedlist.Add(item);
                    var checkingDontSendFlag = _commonService.GetUserBasicInfoUsingEmail(item, queuedEmail.OrganizationId);
                    if (checkingDontSendFlag != null && checkingDontSendFlag.DontSendEmail == true)
                    {
                        updatedlist.Remove(item);
                    }
                }
                queuedEmail.CC = string.Join(";", updatedlist);
            }


            if (!string.IsNullOrEmpty(queuedEmail.CC))
            {
                totalreceipients = queuedEmail.CC.Count(x => x == '@') + totalreceipients;
            }
            queuedEmail.TotalRecipients = totalreceipients;

            if (userId > 0)
                queuedEmail.CreatedBy = userId;
            
            var encryptedEmail = _commonService.EmailEncrypt(queuedEmail.To);
            encryptedEmail = HttpUtility.UrlEncode(encryptedEmail);
            queuedEmail.Body = queuedEmail.Body.Replace("%UnsubEmail%", encryptedEmail);

            _repository.Insert(queuedEmail);
        }

        public void InsertQueuedEmailRange(IEnumerable<QueuedEmail> queuedEmails)
        {
            foreach (var queuedEmail in queuedEmails)
            {
                int totalreceipients = 1;

                var checkFlagDontSendEmail = _commonService.GetUserBasicInfoUsingEmail(queuedEmail.To, queuedEmail.OrganizationId);
                if (checkFlagDontSendEmail != null && checkFlagDontSendEmail.DontSendEmail == true)
                {
                    if (string.IsNullOrEmpty(queuedEmail.CC))
                    {
                        queuedEmail.To = "noemail@ppnsports.com";   // if DontSendEmail is true, then send email to "noemail@ppnsports.com" so it gets skipped in below Insert case
                    }
                    else
                    {
                        totalreceipients = 0;
                        queuedEmail.To = "no-reply@ppnsports.com";  // If CC is not null, then replace TO field so that parents will get emails
                    }
                }


                // Removing emails that have DontSendEmail flag set as True from CC 
                if (!string.IsNullOrEmpty(queuedEmail.CC))
                {
                    var sArray = queuedEmail.CC.Split(';');
                    var updatedlist = new List<string>();
                    foreach (var item in sArray)
                    {
                        updatedlist.Add(item);
                        var checkingDontSendFlag = _commonService.GetUserBasicInfoUsingEmail(item, queuedEmail.OrganizationId);
                        if (checkingDontSendFlag != null && checkingDontSendFlag.DontSendEmail == true)
                        {
                            updatedlist.Remove(item);
                        }
                    }
                    queuedEmail.CC = string.Join(";", updatedlist);
                }

                if (!string.IsNullOrEmpty(queuedEmail.CC))
                {
                    totalreceipients = queuedEmail.CC.Count(x => x == '@') + totalreceipients;
                }
                queuedEmail.TotalRecipients = totalreceipients;
                var encryptedEmail = _commonService.EmailEncrypt(queuedEmail.To);
                queuedEmail.Body = queuedEmail.Body.Replace("%UnsubEmail%", encryptedEmail);
            }
            _repository.InsertRange(queuedEmails.Where(x => x.To != "noemail@ppnsports.com"));
        }

        public void UpdateQueuedEmail(QueuedEmail queuedEmail)
        {
            if (queuedEmail == null)
                throw new ArgumentNullException("queuedEmail");
            if (queuedEmail.To == "noemail@ppnsports.com")
                return;

            var checkFlagDontSendEmail = _commonService.GetUserBasicInfoUsingEmail(queuedEmail.To, queuedEmail.OrganizationId);
            if (checkFlagDontSendEmail.DontSendEmail == true)
                return;

            Update(queuedEmail);

        }

        public void DeleteQueuedEmail(QueuedEmail queuedEmail)
        {
            if (queuedEmail == null)
                throw new ArgumentNullException("queuedEmail");

            Delete(queuedEmail);


            //event notification
            //  _eventPublisher.EntityDeleted(queuedEmail);
        }

        public QueuedEmail GetQueuedEmailById(int queuedEmailId)
        {
            if (queuedEmailId == 0)
                return null;

            return Find(queuedEmailId);
        }

        public IList<QueuedEmail> GetQueuedEmailsByIds(int[] queuedEmailIds)
        {
            if (queuedEmailIds == null || queuedEmailIds.Length == 0)
                return new List<QueuedEmail>();

            var query = from qe in _repository.Queryable()
                        where queuedEmailIds.Contains(qe.Id)
                        select qe;
            var queuedEmails = query.ToList();
            //sort by passed identifiers
            var sortedQueuedEmails = new List<QueuedEmail>();
            foreach (int id in queuedEmailIds)
            {
                var queuedEmail = queuedEmails.Find(x => x.Id == id);
                if (queuedEmail != null)
                    sortedQueuedEmails.Add(queuedEmail);
            }
            return sortedQueuedEmails;
        }

        /// <summary>
        /// Gets all queued emails
        /// </summary>
        /// <param name="fromEmail">From Email</param>
        /// <param name="toEmail">To Email</param>
        /// <param name="createdFromUtc">Created date from (UTC); null to load all records</param>
        /// <param name="createdToUtc">Created date to (UTC); null to load all records</param>
        /// <param name="loadNotSentItemsOnly">A value indicating whether to load only not sent emails</param>
        /// <param name="maxSendTries">Maximum send tries</param>
        /// <param name="loadNewest">A value indicating whether we should sort queued email descending; otherwise, ascending.</param>
        /// <param name="pageIndex">Page index</param>
        /// <param name="pageSize">Page size</param>
        /// <returns>Email item list</returns>
        public virtual IPagedList<QueuedEmail> SearchEmails(string fromEmail,
            string toEmail, DateTime? createdFromUtc, DateTime? createdToUtc,
            bool loadNotSentItemsOnly, int maxSendTries,
            bool loadNewest, int pageIndex, int pageSize, int? createdBy = null, int? organizationId = null, string subject = "", string body = "")
        {
            fromEmail = (fromEmail ?? String.Empty).Trim();
            toEmail = (toEmail ?? String.Empty).Trim();

            var query = _repository.Queryable();
            if (!String.IsNullOrEmpty(fromEmail))
                query = query.Where(qe => qe.From.Contains(fromEmail));
            if (!String.IsNullOrEmpty(toEmail))
                query = query.Where(qe => qe.To.Contains(toEmail) || qe.CC.Contains(toEmail));
            if (createdFromUtc.HasValue)
                query = query.Where(qe => qe.CreatedOnUtc >= createdFromUtc);
            if (createdToUtc.HasValue)
                query = query.Where(qe => qe.CreatedOnUtc <= createdToUtc);
            if (loadNotSentItemsOnly)
                query = query.Where(qe => !qe.SentOnUtc.HasValue);
            if (!string.IsNullOrEmpty(subject))
                query = query.Where(qe => qe.Subject.Contains(subject));
            if (!string.IsNullOrEmpty(body))
                query = query.Where(qe => qe.Body.Contains(body));
            query = query.Where(qe => qe.SentTries < maxSendTries);
            if (createdBy > 0)
                query = query.Where(qe => qe.CreatedBy == createdBy);
            if (organizationId > 0)
                query = query.Where(qe => qe.OrganizationId == organizationId);
            query = query.OrderByDescending(qe => qe.CreatedOnUtc);
            //query = loadNewest ?
            //    ((IOrderedQueryable<QueuedEmail>)query).ThenByDescending(qe => qe.CreatedOnUtc) :
            //    ((IOrderedQueryable<QueuedEmail>)query).ThenBy(qe => qe.CreatedOnUtc);
            var queuedEmails = new PagedList<QueuedEmail>(query, pageIndex, pageSize);
            return queuedEmails;
        }

        public void DeleteAllEmails()
        {
            try
            {
                var queuedEmails = _repository.Queryable().ToList();
                foreach (var qe in queuedEmails)
                    _repository.Delete(qe);
            }
            catch (Exception)
            {

                throw;
            }
        }
    }
}
