using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Web.Hosting;
using PPN.Entities.Models.Notification;
using PPN.Entities.StoredProcedures.Models.EmailScheduler;
using PPN.Service.Notification;
using Quartz;

namespace PPN.API.Job
{
    [DisallowConcurrentExecution]
    public class SendQueueEmailJob : IJob
    {
        private readonly IQueuedEmailSpService _queuedEmailSpService;
        public SendQueueEmailJob(IQueuedEmailSpService queuedEmailService)
        {
            _queuedEmailSpService = queuedEmailService;
        }
        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["EnableQueuedEmailJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            const int maxTries = 5;
            int sentFromEmail1 = 0, sentFromEmail2 = 0;
            var queuedEmails = _queuedEmailSpService.GetEmails(0, maxTries, 14, out sentFromEmail1, out sentFromEmail2);
            foreach (var queuedEmail in queuedEmails)
            {
                var bcc = String.IsNullOrWhiteSpace(queuedEmail.Bcc) ? null : queuedEmail.Bcc.Split(new[] { ';' }, StringSplitOptions.RemoveEmptyEntries);
                var cc = String.IsNullOrWhiteSpace(queuedEmail.CC) ? null : queuedEmail.CC.Split(new[] { ';' }, StringSplitOptions.RemoveEmptyEntries);
                //if (bcc != null)
                //    bcc = bcc.Where(x => x != queuedEmail.To).ToArray();
                try
                {
                    if (cc != null &&cc.Any())
                        cc = cc.Where(x => x != queuedEmail.To).ToArray();
                }
                catch (Exception ex)
                {

                    cc = null;
                }
                
                try
                {
                    var emailAccount = new EmailAccount();
                    if ((queuedEmail.From == "no-reply@ppnsports.com" && sentFromEmail1 > 1985) || (queuedEmail.From == "no-reply1@ppnsports.com" && sentFromEmail2 > 1985) || queuedEmail.SentTries >= 3)
                    {
                        emailAccount = new EmailAccount
                        {
                            Email = ConfigurationManager.AppSettings["AmazonPPNEmail"],
                            DisplayName = ConfigurationManager.AppSettings["AmazonDisplayName"],
                            Host = ConfigurationManager.AppSettings["AmazonHost"],
                            Port = Convert.ToInt32(ConfigurationManager.AppSettings["AmazonPort"]),
                            Username = ConfigurationManager.AppSettings["AmazonSMTPUserName"],
                            Password = ConfigurationManager.AppSettings["AmazonSMTPPassword"],
                            EnableSsl = true,
                            UseDefaultCredentials = false
                        };
                        queuedEmail.FromName = ConfigurationManager.AppSettings["AmazonDisplayName"];
                        queuedEmail.From = ConfigurationManager.AppSettings["AmazonPPNEmail"];
                    }
                    else
                    {
                        emailAccount = new EmailAccount
                        {
                            Email = queuedEmail.Email,
                            DisplayName = queuedEmail.DisplayName,
                            Host = queuedEmail.Host,
                            Port = queuedEmail.Port,
                            Username = queuedEmail.Username,
                            Password = queuedEmail.Password,
                            EnableSsl = queuedEmail.EnableSsl,
                            UseDefaultCredentials = queuedEmail.UseDefaultCredentials
                        };
                    }
                    
                    EmailSender.SendEmail(emailAccount,
                       queuedEmail.Subject,
                       queuedEmail.Body,
                       queuedEmail.From,
                       queuedEmail.FromName,
                       queuedEmail.To,
                       queuedEmail.ToName,
                       queuedEmail.ReplyTo,
                       queuedEmail.ReplyToName,
                       bcc, cc,queuedEmail.AttachmentFileName,queuedEmail.AttachmentFilePath);

                    var data = new QueuedEmail_UpdateInput
                    {
                        ActionType = "UPDATE",
                        Id = queuedEmail.Id,
                        SentTries = 0,
                        SentOnUtc = DateTime.UtcNow
                    };
                    _queuedEmailSpService.UpdateQueuedEmail(ref data);
                    // queuedEmail.SentOnUtc = DateTime.UtcNow;
                }
                catch (Exception exc)
                {
                   
                    try
                    {
                        var data = new QueuedEmail_UpdateInput
                        {
                            ActionType = "UPDATE",
                            Id = queuedEmail.Id,
                            SentTries = 1,
                            SentOnUtc = null
                        };
                        _queuedEmailSpService.UpdateQueuedEmail(ref data);


                        var queuedEmailExceptionPath = HostingEnvironment.MapPath("~/App_QueuedEmailException/" + DateTime.UtcNow.ToString("dd-MM-yyyy-hh-mm-ss") + ".txt");
                        if (queuedEmailExceptionPath != null)
                        {
                            var tsw3 = new StreamWriter(queuedEmailExceptionPath, true);
                            //Writing text to the file.
                            tsw3.WriteLine("Exception: ");
                            tsw3.WriteLine(queuedEmail.To);
                            tsw3.WriteLine(exc.ToString());
                            //Close the file.
                            tsw3.Close();
                        }
                    }
                    catch (Exception ex)
                    {
                        try
                        {
                            var queuedEmailExceptionPath = HostingEnvironment.MapPath("~/App_QueuedEmailException/DB-error-" + DateTime.UtcNow.ToString("dd-MM-yyyy-hh-mm-ss") + ".txt");
                            if (queuedEmailExceptionPath != null)
                            {
                                var tsw3 = new StreamWriter(queuedEmailExceptionPath, true);
                                //Writing text to the file.
                                tsw3.WriteLine("Exception: ");
                                tsw3.WriteLine(queuedEmail.To);
                                tsw3.WriteLine(exc.ToString());
                                //Close the file.
                                tsw3.Close();
                            }

                        }
                        catch (Exception ex4)
                        {

                            //throw;
                        }
                    }
                }
            }
        }
    }


    public class EmailSender
    {
        /// <summary>
        /// Sends an email
        /// </summary>
        /// <param name="emailAccount">Email account to use</param>
        /// <param name="subject">Subject</param>
        /// <param name="body">Body</param>
        /// <param name="fromAddress">From address</param>
        /// <param name="fromName">From display name</param>
        /// <param name="toAddress">To address</param>
        /// <param name="toName">To display name</param>
        /// <param name="replyTo">ReplyTo address</param>
        /// <param name="replyToName">ReplyTo display name</param>
        /// <param name="bcc">BCC addresses list</param>
        /// <param name="cc">CC addresses list</param>
        /// <param name="attachmentFileName"></param>
        /// <param name="attachmentFilePath"></param>
        public static void SendEmail(EmailAccount emailAccount, string subject, string body,
           string fromAddress, string fromName, string toAddress, string toName,
            string replyTo = null, string replyToName = null,
           IEnumerable<string> bcc = null, IEnumerable<string> cc = null,string attachmentFileName=null,string attachmentFilePath=null)
        {
            var message = new MailMessage {From = new MailAddress(fromAddress, fromName)};
            //from, to, reply to
            message.To.Add(new MailAddress(toAddress, toName));
            if (!String.IsNullOrEmpty(replyTo))
            {
                message.ReplyToList.Add(new MailAddress(replyTo, replyToName));
            }
            //BCC
            if (bcc != null)
            {
                try
                {
                    foreach (var address in bcc.Where(bccValue => !String.IsNullOrWhiteSpace(bccValue)))
                    {
                        if (!string.IsNullOrEmpty(address))
                        message.Bcc.Add(address.Trim());
                    }
                }
                catch (Exception ex)
                {
                    
                   
                }
              
            }
            //CC
            if (cc != null)
            {
                try
                {
                    foreach (var address in cc.Where(ccValue => !String.IsNullOrWhiteSpace(ccValue)))
                    {
                        if (!string.IsNullOrEmpty(address))
                        message.CC.Add(address.Trim());
                    }
                }
                catch (Exception ex)
                {


                }
               
            }

            if (!string.IsNullOrEmpty(attachmentFilePath))
            {
                var attachmentFilePathList = attachmentFilePath.Split('|');
                var attachmentFileNameList = attachmentFileName.Split('|');
                for (int i = 0; i < attachmentFilePathList.Length; i++)
                {
                    var item = attachmentFilePathList[i];
                    if (File.Exists(HostingEnvironment.MapPath(item)))
                    {
                        try
                        {
                            var currentattachmentFilePath = HostingEnvironment.MapPath(item);
                            var attachment = new Attachment(currentattachmentFilePath);
                            attachment.ContentDisposition.CreationDate = File.GetCreationTime(currentattachmentFilePath);
                            attachment.ContentDisposition.ModificationDate = File.GetLastWriteTime(currentattachmentFilePath);
                            attachment.ContentDisposition.ReadDate = File.GetLastAccessTime(currentattachmentFilePath);
                            if (attachmentFileNameList.Length > i)
                            {
                                if (!String.IsNullOrEmpty(attachmentFileNameList[i]))
                                {
                                    attachment.Name = attachmentFileNameList[i];
                                }
                            }
                            message.Attachments.Add(attachment);
                        }
                        catch (Exception)
                        {

                        }
                    }
                }

            }
            //content
            message.Subject = subject;
            message.Body = body;
            message.IsBodyHtml = true;
            //send email
            using (var smtpClient = new SmtpClient())
            {
                smtpClient.UseDefaultCredentials = emailAccount.UseDefaultCredentials;
                smtpClient.Host = emailAccount.Host;
                smtpClient.Port = emailAccount.Port;
                smtpClient.EnableSsl = emailAccount.EnableSsl;
                smtpClient.Credentials = emailAccount.UseDefaultCredentials ? CredentialCache.DefaultNetworkCredentials : new NetworkCredential(emailAccount.Username, emailAccount.Password);
                smtpClient.Send(message);
            }
        }

    }
}