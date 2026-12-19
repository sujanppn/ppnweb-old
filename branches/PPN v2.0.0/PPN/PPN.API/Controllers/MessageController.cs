using System;
using System.Collections.Generic;
using System.Dynamic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using Elmah;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModelService;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Message;
using PPN.Service.Message;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using System.Net.Http.Headers;
using System.Linq;
using WebApi.OutputCache.V2;
using PPN.Entities.Models.Partner;
using PPN.Service.Partner;

namespace PPN.API.Controllers
{
    [RoutePrefix("api/Message")]
    [Authorize]
    public class MessageController : BaseApiController
    {
        #region Private Fields
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IUserInfoService _userInfoService;
        private readonly CustomUserManager _userManager;
        private readonly IMessageService _messageService;
        private readonly IMessageNotifyViewService _messageNotifyViewService;
        private UserInfo _user;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IPushNotificationSender _pushNotificationSender;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IPartnerService _partnerService;
        private readonly IRecruitingCoachService _recruitingCoachService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IUserContactedPartnerService _userContactedPartnerService;
        private readonly IGuardianViewModelService _guardianViewModelService;
        private readonly IUserProfileService _userProfileService;
        #endregion

        #region Constructor

        public MessageController(IUnitOfWorkAsync unitOfWorkAsync, UserInfoService userInfoService, IMessageService messageService, IMessageNotifyViewService messageNotifyViewService
            , IQueuedEmailService queuedEmailService, IPushNotificationSender pushNotificationSender, IMessageTemplateService messageTemplateService, IRecruitingCoachService recruitingCoachService,
            IUserContactedPartnerService userContactedPartnerService, IPartnerService partnerService, IUserProfileService userProfileService, IOrganizationInfoService organizationInfoService, IGuardianViewModelService guardianViewModelService)

        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _userInfoService = userInfoService;
            _queuedEmailService = queuedEmailService;
            _messageService = messageService;
            _messageNotifyViewService = messageNotifyViewService;
            _pushNotificationSender = pushNotificationSender;
            _userManager = Startup.UserManagerFactory();
            _messageTemplateService = messageTemplateService;
            _recruitingCoachService = recruitingCoachService;
            _organizationInfoService = organizationInfoService;
            _userProfileService = userProfileService;
            _userContactedPartnerService = userContactedPartnerService;
            _partnerService = partnerService;
            _guardianViewModelService = guardianViewModelService;
        }
        #endregion

        [HttpGet]
        [Route("GetInbox")]
        public async Task<IHttpActionResult> GetInbox()
        {
            try
            {
                _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                if (_user == null)
                {
                    ModelState.AddModelError("", "User not valid.");
                    return BadRequest(ModelState);
                }
                var filterParams = ControllerContext.Request.GetQueryNameValuePairs();
                var keyValuePairs = filterParams as IList<KeyValuePair<string, string>> ?? filterParams.ToList();

                bool? isRead = null;
                var isReadValue = keyValuePairs.SingleOrDefault(x => x.Key == "IsRead").Value;
                if (!string.IsNullOrEmpty(isReadValue))
                {
                    isRead = Convert.ToBoolean(isReadValue);
                }

                var isTrash = false;
                var isTrashValue = keyValuePairs.SingleOrDefault(x => x.Key == "IsDeleted").Value;
                if (!string.IsNullOrEmpty(isTrashValue))
                {
                    isTrash = Convert.ToBoolean(isTrashValue);
                }
                var pageNumber = 1;
                var pageNumberValue = keyValuePairs.SingleOrDefault(x => x.Key == "PageNumber").Value;
                if (!string.IsNullOrEmpty(pageNumberValue))
                {
                    pageNumber = Convert.ToInt32(pageNumberValue);
                }

                var pageSize = 5;
                var pageNumberSize = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
                if (!string.IsNullOrEmpty(pageNumberSize))
                {
                    pageSize = Convert.ToInt32(pageNumberSize);
                }
                var data = _messageService.GetInboxMessages(_user.UserId, isTrash, isRead, pageNumber, pageSize, false);
                return Ok(data);
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }

        }
        [HttpGet]
        [Route("GetMessageDetails/{id}")]
        public async Task<IHttpActionResult> GetMessageDetails(string id)
        {
            var model = new MessageDetailModel();
            try
            {
                var guid = new Guid(id);
                //_user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                //if (_user == null)
                //{
                //    ModelState.AddModelError("", "User not valid.");
                //    return BadRequest(ModelState);
                //}
                model = _messageService.GetMessageDetail(CommonHelper.ReqUserId(), guid);
                var messageCount = _messageService.PrivateMessageCount(CommonHelper.ReqUserId());
                var count = new Dictionary<string, int>();
                if (messageCount != null)
                    count.Add(messageCount.UserName, messageCount.UnreadCount);
                else
                    count.Add(_user.UserName, 0);
                _messageNotifyViewService.PushPrivateMessageNotificationToClientsWithCount(count);
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(ModelState);
            }
            return Ok(model);
        }
        [HttpGet]
        [Route("GetDrafts")]
        public async Task<IHttpActionResult> GetDrafts()
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            if (_user == null)
            {
                ModelState.AddModelError("", "User not valid.");
                return BadRequest(ModelState);
            }
            var filterParams = ControllerContext.Request.GetQueryNameValuePairs();
            var keyValuePairs = filterParams as IList<KeyValuePair<string, string>> ?? filterParams.ToList();
            var pageNumber = 1;
            var pageNumberValue = keyValuePairs.SingleOrDefault(x => x.Key == "PageNumber").Value;
            if (!string.IsNullOrEmpty(pageNumberValue))
            {
                pageNumber = Convert.ToInt32(pageNumberValue);
            }
            var pageSize = 5;
            var pageNumberSize = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
            if (!string.IsNullOrEmpty(pageNumberSize))
            {
                pageSize = Convert.ToInt32(pageNumberSize);
            }
            var data = _messageService.GetSentMessages(_user.UserId, "D", false, pageNumber, pageSize, false);
            return Ok(data);
        }

        [HttpGet]
        [Route("GetSentMessages")]
        public async Task<IHttpActionResult> GetSentMessages()
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            if (_user == null)
            {
                ModelState.AddModelError("", "User not valid.");
                return BadRequest(ModelState);
            }

            var filterParams = ControllerContext.Request.GetQueryNameValuePairs();
            var keyValuePairs = filterParams as IList<KeyValuePair<string, string>> ?? filterParams.ToList();
            var pageNumber = 1;
            var pageNumberValue = keyValuePairs.SingleOrDefault(x => x.Key == "PageNumber").Value;
            if (!string.IsNullOrEmpty(pageNumberValue))
            {
                pageNumber = Convert.ToInt32(pageNumberValue);
            }

            var pageSize = 5;
            var pageNumberSize = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
            if (!string.IsNullOrEmpty(pageNumberSize))
            {
                pageSize = Convert.ToInt32(pageNumberSize);
            }
            var data = _messageService.GetSentMessages(_user.UserId, null, false, pageNumber, pageSize);
            return Ok(data);
        }


        [HttpPost]
        [Authorize]
        [Route("DeleteAttachedFile")]
        public async Task<HttpResponseMessage> DeleteAttachedFile(AttachedFileDeleteModel model)
        {
            var result = new CommonResponseModel();
            //var user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            try
            {
                if (!string.IsNullOrEmpty(model.Path))
                {
                    string msgText, msgType;
                    _messageService.DeleteMessageAttechement(model.Guid, model.MessageGUID,CommonHelper.ReqUserId(), out msgText, out msgType);
                    if (msgType == "OK")
                    {
                        var path = HttpContext.Current.Server.MapPath("~/" + model.Path);

                        if (File.Exists(path))
                        {
                            File.Delete(path);
                        }
                        result.IsError = false;
                        result.Message = new List<KeyValue> { new KeyValue() { Key = msgType, Value = msgText } };
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var exceptionResult = new CommonResponseModel();
                exceptionResult.IsError = true;
                exceptionResult.Message = new List<KeyValue> { new KeyValue() { Key = "InnerException", Value = CommonHelper.ExceptionMessage() } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, "");
            }
            return Request.CreateResponse(HttpStatusCode.OK, result);
        }
        // This API is used to send message and file too
        [HttpPost]
        [Authorize]
        [Route("SendMessageV2")]
        public async Task<HttpResponseMessage> SendMessageV2()
        {
            var model = new PrivateMessageSendModel();
            var uploadedFilesInfo = new List<FileInfo>();
            var privateMessageAttachment = new List<PrivateMessageAttachmentModel>();
            var serverFilePath = new string[10];
            var originalFileName = new string[10];
            var reqUserId = CommonHelper.ReqUserId();
            var relativePath = String.Format("/Library/User/{0}/Message", reqUserId.ToString());

            var messageAttachmentPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = GetMultipartProvider(messageAttachmentPath);
            var multiPartResult = await Request.Content.ReadAsMultipartAsync(provider);
            if (multiPartResult.FileData.Any())
            {
                var c = 0;
                if (multiPartResult.FileData.Count > 5)
                {
                    ModelState.AddModelError("", "Maximum 5 files allowed. Try again.");
                    var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
                foreach (var file in multiPartResult.FileData.ToList())
                {
                    originalFileName[c] = file.Headers.ContentDisposition.FileName.TrimStart('\"').TrimEnd('\"');
                    var fInfo = new FileInfo(file.LocalFileName);
                    uploadedFilesInfo.Add(fInfo);
                    c++;
                }
                if (uploadedFilesInfo.Sum(x => x.Length) > CommonHelper.MaxFileSizeInMessage())
                {
                    foreach (var file in uploadedFilesInfo)
                    {
                        file.Delete();
                    }
                    ModelState.AddModelError("", "Attachment File size should not exceed " + CommonHelper.ByteToSizeWithSuffix(CommonHelper.MaxFileSizeInMessage()));
                    var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
                else
                {
                    var count = 0;
                    foreach (var file in uploadedFilesInfo)
                    {
                        var mimeType = UtilityHelpers.GetContentType(originalFileName[count]);
                        var extension = Path.GetExtension(originalFileName[count]);
                        serverFilePath[count] = relativePath + "/" + Guid.NewGuid().ToString() + extension;
                        privateMessageAttachment.Add(new PrivateMessageAttachmentModel
                        {
                            FileType = "F",
                            Codec = "",
                            FileExtension = extension,
                            FilePath = serverFilePath[count],
                            FileSizeInBytes = file.Length,
                            MimeType = mimeType,
                            FileName = originalFileName[count],
                        });
                        count++;
                    }
                }
            }
            model = (PrivateMessageSendModel)GetFormData<PrivateMessageSendModel>(multiPartResult);
            var ismodelvalid = true;
            if (model.MessageState != "D")
            {
                // If ToPartnerEmail is empty, then Recipients value is mandatory
                if (string.IsNullOrEmpty(model.ToPartnerEmail))
                {
                    if (model.Recipients == null || model.Recipients.Length == 0)
                    {
                        ModelState.AddModelError("", "Recipient(s) Required");
                        ismodelvalid = false;
                    }
                }
               
                if (string.IsNullOrEmpty(model.Subject))
                {
                    ModelState.AddModelError("", "Subject is Required");
                    ismodelvalid = false;
                }
                if (string.IsNullOrEmpty(model.Text))
                {
                    ModelState.AddModelError("", "Message is Required");
                    ismodelvalid = false;
                }
                if (multiPartResult.FileData.Count > 5)
                {
                    ModelState.AddModelError("", "Maximum 5 files allowed. Try again.");
                    ismodelvalid = false;
                }

            }
            if (!ismodelvalid)
            {
                foreach (var file in uploadedFilesInfo)
                {
                    file.Delete();
                }
                var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            var data = new PrivateMessageSendInputModel
            {
                ActionType = ((model.MessageState == "D" || model.MessageState == "N") && !String.IsNullOrEmpty(model.PrivateMessageGuid)) ? "UPDATE" : "ADD",
                MessageState = model.MessageState,
                InviteesListXml = model.RecipientsXml
            };

            if (model.ParentId != "")
                data.ParentGUID = new Guid(model.ParentId);
            if (model.PrivateMessageGuid != "")
                data.PrivateMessageGUID = new Guid(model.PrivateMessageGuid);
            data.AuthorId = CommonHelper.ReqUserId(); //_user.UserId;
            data.CreatedOnUtc = DateTime.UtcNow;
            data.Text = model.Text;
            data.Subject = model.Subject;
            data.SentOnUtc = DateTime.UtcNow;
            data.PrivateMessageAttachment = privateMessageAttachment.AsEnumerable();
            if (model.SelectedPartnerId != null && model.SelectedPartnerId > 0)
                data.IsPartnerEmail = true;
            _messageService.PrivateMessageUpdate(ref data);

            var prevAttachedFiles = new List<MessageAttachedFilePathModel>();

            if (data.PrivateMessageGUID != null && data.MessageState.ToUpper() == "N")
            {
                // In case of draft, get all attached files details
                prevAttachedFiles = _messageService.GetMessageAttachedFilePath(data.PrivateMessageGUID.Value, CommonHelper.ReqUserId());
                List<PrivateMessageAttachmentModel> oldFiles = new List<PrivateMessageAttachmentModel>();
                foreach(var item in prevAttachedFiles)
                {
                    PrivateMessageAttachmentModel m = new PrivateMessageAttachmentModel();
                    m.FileName = item.FileName;
                    m.FilePath = item.FilePath;
                    oldFiles.Add(m);
                }
                data.PrivateMessageAttachment = oldFiles.AsEnumerable();
            }

            var counter = 0;

            if (_user == null)
                _user = _userInfoService.GetUserById(reqUserId);
            foreach (var file in uploadedFilesInfo)
            {

                file.CopyTo(HttpContext.Current.Server.MapPath(serverFilePath[counter]), true);
                file.Delete();
                counter++;
            }

            #region Only For Sending email to partner case
            // For sending only email to partner case - This is executed only when someone clicks on partner email from Partners page and is redirected to Message module
            // This is completely different usecase than normal message sending case
            if (model.SelectedPartnerId != null && model.SelectedPartnerId > 0 )
            {
                var attachmentFileName = string.Empty;
                var attachmentFilePath = string.Empty;
                if (data.PrivateMessageAttachment != null && data.PrivateMessageAttachment.Any())
                {
                    attachmentFileName = string.Join("|", data.PrivateMessageAttachment.Select(x => x.FileName));
                    attachmentFilePath = string.Join("|", data.PrivateMessageAttachment.Select(x => x.FilePath));

                }

                var queuedEmail = new QueuedEmail
                {
                    AttachmentFileName = attachmentFileName,
                    AttachmentFilePath = attachmentFilePath,
                    Bcc = null,
                    Body = model.Text,
                    Subject = model.Subject,
                    CC = "",
                    CreatedOnUtc = DateTime.UtcNow
                };
                //  if (emailAccount != null) 
                queuedEmail.EmailAccountId = 1;
                queuedEmail.From = _user.UserEmail;
                queuedEmail.FromName = _user.FirstName + " " + _user.LastName;
                queuedEmail.Priority = 20;
                queuedEmail.ReplyTo = null;
                queuedEmail.ReplyToName = null;
                queuedEmail.SentTries = 0;
                queuedEmail.To = model.ToPartnerEmail;
                queuedEmail.ToName = "";
                if (model.OrganizationId > 0)
                {
                    queuedEmail.OrganizationId = model.OrganizationId;
                }
                _queuedEmailService.InsertQueuedEmail(queuedEmail, _user.UserId, model.OrganizationId);

                var partnerdata = _partnerService.Find(model.SelectedPartnerId);
                PartnersContactedDetails partner = new PartnersContactedDetails();
                var userId = CommonHelper.ReqUserId();
                var userInfo = _userProfileService.GetUserBasicInfo(userId);
                partner.UserId = userId;
                partner.FullNameContactedBy = userInfo.FullName;
                partner.UserEmail = userInfo.UserEmail;
                partner.UserPhone = userInfo.UserPhone;
                partner.Partnerid = model.SelectedPartnerId;
                partner.ContactedPartner = partnerdata.PartnerName;
                partner.ByText = false;
                partner.ByCall = false;
                partner.ByEmail = true;
                partner.ContactedDate = DateTime.UtcNow;
                partner.UserType = userInfo.UserType;
                _userContactedPartnerService.Insert(partner);

                _unitOfWorkAsync.SaveChanges();
                return Request.CreateResponse(HttpStatusCode.OK, new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = false });
            }
            #endregion

            if (data.MsgType == "OK")
            {
                if (model.MessageState != "D")
                {
                    var notificationReceivers = _messageService.PrivateMessageNotificationCount(_user.UserId, model.RecipientsXml);

                    if (notificationReceivers != null && notificationReceivers.Any())
                    {
                        _messageNotifyViewService.PushPrivateMessageNotificationToClientsWithCount(notificationReceivers.ToDictionary(x => x.UserName, x => x.UnreadCount));
                        var pushMessage = "You have received a PPN message from " + _user.FirstName + " " + _user.LastName;

                        var customData = new JObject
                        {
                                                                    {"Module", "Message"},
                                                                    {"Action", "Inbox"},
                                                                    {"MessageGUID",data.ReturnPrimaryGUID}};

                        _pushNotificationSender.SendNotificationToDevice(notificationReceivers.Select(x => x.UserId).ToArray(), pushMessage, customData);
                        var userNameList = notificationReceivers.Select(item => item.UserName).ToList();
                        //todo need to add new contion on PrivateMessageSendModel -- Send Message and Email
                        if (model.SendMessageAndMail != null && model.SendMessageAndMail == true)
                        {
                            var listemail = _userInfoService.Queryable().Where(x => userNameList.Contains(x.UserName)).Select(x => new UserIdEmail()
                            {
                                UserId = x.UserId,
                                UserEmail = x.UserEmail
                            }).ToList();
                            var userGuardiansOfReceivers = _guardianViewModelService.GetNotifiableGuardians(listemail.Select(x => x.UserId).ToList());

                            foreach (var item in listemail)
                            {
                                var toEmail = item.UserEmail;
                                var cc = string.Empty;
                                if (userGuardiansOfReceivers.Any() && userGuardiansOfReceivers.Any(x => x.UserId == item.UserId))
                                {
                                    cc = string.Join(";", userGuardiansOfReceivers.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                                }

                                var attachmentFileName = string.Empty;
                                var attachmentFilePath = string.Empty;
                                if (data.PrivateMessageAttachment != null && data.PrivateMessageAttachment.Any())
                                {
                                    attachmentFileName = string.Join("|", data.PrivateMessageAttachment.Select(x => x.FileName));
                                    attachmentFilePath = string.Join("|", data.PrivateMessageAttachment.Select(x => x.FilePath));

                                }

                                var queuedEmail = new QueuedEmail
                                {
                                    AttachmentFileName = attachmentFileName,
                                    AttachmentFilePath = attachmentFilePath,
                                    Bcc = null,
                                    Body = model.Text,
                                    Subject = model.Subject,
                                    CC = cc,
                                    CreatedOnUtc = DateTime.UtcNow
                                };
                                //  if (emailAccount != null) 
                                queuedEmail.EmailAccountId = 1;// todo: need to work on this section // emailAccount.Id;
                                queuedEmail.From = _user.UserEmail;
                                queuedEmail.FromName = _user.FirstName + " " + _user.LastName;
                                queuedEmail.Priority = 20;
                                queuedEmail.ReplyTo = null;
                                queuedEmail.ReplyToName = null;
                                //queuedEmail.SentOnUtc = null,
                                queuedEmail.SentTries = 0;
                                queuedEmail.To = toEmail;
                                queuedEmail.ToName = "";
                                if (model.OrganizationId > 0)
                                {
                                    queuedEmail.OrganizationId = model.OrganizationId;
                                }
                                _queuedEmailService.InsertQueuedEmail(queuedEmail, _user.UserId, model.OrganizationId);
                            }

                            _unitOfWorkAsync.SaveChanges();
                        }
                    }
                }
                //data.ReturnPrimaryId
                return Request.CreateResponse(HttpStatusCode.OK, new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = false });
            }
            ModelState.AddModelError("", data.MsgText);

            foreach (var file in uploadedFilesInfo)
            {
                file.Delete();
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true });

        }
        //[HttpPost]
        //// This API can be used to send message only. It doesn't support File Attachments.
        //[Route("SendMessage")]
        ////public async Task<IHttpActionResult> SendMessage(PrivateMessageSendModel model)
        //public async Task<HttpResponseMessage> SendMessage(PrivateMessageSendModel model)
        //{
        //    try
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
        //        if (model == null)
        //        {
        //            ModelState.AddModelError("", "Please Review your form");
        //            //return BadRequest(ModelState);
        //            var response = new CommonResponseModel
        //            {
        //                Message = CommonHelper.GetModelStateError(ModelState),
        //                IsError = true
        //            };
        //            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        //        }
        //        if (!ModelState.IsValid)
        //        {
        //            //return BadRequest(ModelState);
        //            var response = new CommonResponseModel
        //            {
        //                Message = CommonHelper.GetModelStateError(ModelState),
        //                IsError = true
        //            };
        //            return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        //        }

        //        if (model.MessageState != "D")
        //        {
        //            var ismodelvalid = true;
        //            if (model.Recipients == null || model.Recipients.Length == 0)
        //            {
        //                ModelState.AddModelError("", "Recipient(s) Required");
        //                ismodelvalid = false;
        //            }
        //            if (string.IsNullOrEmpty(model.Subject))
        //            {
        //                ModelState.AddModelError("", "Subject is Required");
        //                ismodelvalid = false;
        //            }
        //            if (string.IsNullOrEmpty(model.Text))
        //            {
        //                ModelState.AddModelError("", "Message is Required");
        //                ismodelvalid = false;
        //            }
        //            if (!ismodelvalid)
        //            {
        //               // return BadRequest(ModelState);
        //                var response = new CommonResponseModel
        //                {
        //                    Message = CommonHelper.GetModelStateError(ModelState),
        //                    IsError = true
        //                };
        //                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        //            }
        //        }
        //        _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
        //        var privateMessageAttachment = new List<PrivateMessageAttachmentModel>();
        //        var data = new PrivateMessageSendInputModel
        //        {
        //            ActionType = ((model.MessageState == "D" || model.MessageState == "N") && !String.IsNullOrEmpty(model.PrivateMessageGuid)) ? "UPDATE" : "ADD",
        //            MessageState = model.MessageState,
        //            InviteesListXml = model.RecipientsXml
        //        };
        //        if (model.ParentId != "")
        //            data.ParentGUID = new Guid(model.ParentId);
        //        if (model.PrivateMessageGuid != "")
        //            data.PrivateMessageGUID = new Guid(model.PrivateMessageGuid);
        //        data.AuthorId = CommonHelper.ReqUserId(); //_user.UserId;
        //        data.CreatedOnUtc = DateTime.UtcNow;
        //        data.Text = model.Text;
        //        data.Subject = model.Subject;
        //        data.SentOnUtc = DateTime.UtcNow;
        //        data.PrivateMessageAttachment = privateMessageAttachment.AsEnumerable();
        //        _messageService.PrivateMessageUpdate(ref data);
        //        if (data.MsgType == "OK")
        //        {
        //            if (model.MessageState != "D")
        //            {
        //                var notificationReceivers = _messageService.PrivateMessageNotificationCount(_user.UserId, model.RecipientsXml);

        //                if (notificationReceivers != null && notificationReceivers.Any())
        //                {
        //                    _messageNotifyViewService.PushPrivateMessageNotificationToClientsWithCount(notificationReceivers.ToDictionary(x => x.UserName, x => x.UnreadCount));
        //                    var pushMessage = "You have received a PPN message from " + _user.FirstName + " " + _user.LastName;

        //                    var customData = new JObject
        //                {
        //                                                            {"Module", "Message"},
        //                                                            {"Action", "Inbox"},
        //                                                            {"MessageGUID",data.ReturnPrimaryGUID}};

        //                    _pushNotificationSender.SendNotificationToDevice(notificationReceivers.Select(x => x.UserId).ToArray(), pushMessage, customData);
        //                    var userNameList = notificationReceivers.Select(item => item.UserName).ToList();
        //                    //todo need to add new condition on PrivateMessageSendModel -- Send Message and Email
        //                    if (model.SendMessageAndMail != null && model.SendMessageAndMail == true)
        //                    {
        //                        var listemail = _userInfoService.Queryable().Where(x => userNameList.Contains(x.UserName)).Select(x => new UserIdEmail()
        //                        {
        //                            UserId = x.UserId,
        //                            UserEmail = x.UserEmail
        //                        }).ToList();
        //                        var userGuardiansOfReceivers = _guardianViewModelService.GetNotifiableGuardians(listemail.Select(x => x.UserId).ToList());

        //                        foreach (var item in listemail)
        //                        {
        //                            var toEmail = item.UserEmail;
        //                            var cc = string.Empty;
        //                            if (userGuardiansOfReceivers.Any() && userGuardiansOfReceivers.Any(x => x.UserId == item.UserId))
        //                            {
        //                                cc = string.Join(";", userGuardiansOfReceivers.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
        //                            }
        //                            var queuedEmail = new QueuedEmail
        //                            {
        //                                AttachmentFileName = null,
        //                                AttachmentFilePath = null,
        //                                Bcc = null,
        //                                Body = model.Text,
        //                                Subject = model.Subject,
        //                                CC = cc,
        //                                CreatedOnUtc = DateTime.UtcNow
        //                            };
        //                            //  if (emailAccount != null) 
        //                            queuedEmail.EmailAccountId = 1;// todo: need to work on this section // emailAccount.Id;
        //                            queuedEmail.From = _user.UserEmail;
        //                            queuedEmail.FromName = _user.FirstName + " " + _user.LastName;
        //                            queuedEmail.Priority = 20;
        //                            queuedEmail.ReplyTo = null;
        //                            queuedEmail.ReplyToName = null;
        //                            //queuedEmail.SentOnUtc = null,
        //                            queuedEmail.SentTries = 0;
        //                            queuedEmail.To = toEmail;
        //                            queuedEmail.ToName = "";
        //                            if (model.OrganizationId > 0)
        //                            {
        //                                queuedEmail.OrganizationId = model.OrganizationId;
        //                            }
        //                            _queuedEmailService.InsertQueuedEmail(queuedEmail, _user.UserId, model.OrganizationId);
        //                        }
        //                        _unitOfWorkAsync.SaveChanges();
        //                    }
        //                }
        //            }
        //            dynamic response = new ExpandoObject();
        //            response.Message = "success";
        //            //data.ReturnPrimaryId
        //            return Ok(response);
        //        }
        //        //ModelState.AddModelError("", data.MsgText);
        //        //return BadRequest(ModelState);
        //        return Request.CreateResponse(HttpStatusCode.OK, new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = data.MsgText } }, IsError = false });
        //    }
        //    catch (Exception ex)
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(ex);
        //        ModelState.AddModelError("", CommonHelper.ExceptionMessage());
        //        //return BadRequest(ModelState);
        //        var response = new CommonResponseModel
        //        {
        //            Message = CommonHelper.GetModelStateError(ModelState),
        //            IsError = true
        //        };
        //        return Request.CreateResponse(HttpStatusCode.BadRequest, response);
        //    }
        //}

        /// <summary>
        /// Action is used to send private message to team, group and individuals
        /// Also used to save message as draft  
        /// </summary>
        /// <returns>HTTP Response</returns>


        [HttpPost]
        // This API can be used to send message only. It doesn't support File Attachments.
        [Route("SendMessage")]
        public async Task<IHttpActionResult> SendMessage(PrivateMessageSendModel model)
        {
            try
            {
              
                if (model == null)
            {
                ModelState.AddModelError("", "Please Review your form");
                return BadRequest(ModelState);
            }
            if (!ModelState.IsValid)
                return BadRequest(ModelState);
            if (model.MessageState != "D")
            {
                var ismodelvalid = true;
                if (model.Recipients == null || model.Recipients.Length == 0)
                {
                    ModelState.AddModelError("", "Recipient(s) Required");
                    ismodelvalid = false;
                }
                if (string.IsNullOrEmpty(model.Subject))
                {
                    ModelState.AddModelError("", "Subject is Required");
                    ismodelvalid = false;
                }
                if (string.IsNullOrEmpty(model.Text))
                {
                    ModelState.AddModelError("", "Message is Required");
                    ismodelvalid = false;
                }
                if (!ismodelvalid)
                {
                    return BadRequest(ModelState);
                }
            }
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var privateMessageAttachment = new List<PrivateMessageAttachmentModel>();
            var data = new PrivateMessageSendInputModel
            {
                ActionType = ((model.MessageState == "D" || model.MessageState == "N") && !String.IsNullOrEmpty(model.PrivateMessageGuid)) ? "UPDATE" : "ADD",
                MessageState = model.MessageState,
                InviteesListXml = model.RecipientsXml
            };
            if (model.ParentId != "")
                data.ParentGUID = new Guid(model.ParentId);
            if (model.PrivateMessageGuid != "")
                data.PrivateMessageGUID = new Guid(model.PrivateMessageGuid);
            data.AuthorId = CommonHelper.ReqUserId(); //_user.UserId;
            data.CreatedOnUtc = DateTime.UtcNow;
            data.Text = model.Text;
            data.Subject = model.Subject;
            data.SentOnUtc = DateTime.UtcNow;
            data.PrivateMessageAttachment = privateMessageAttachment.AsEnumerable();
            _messageService.PrivateMessageUpdate(ref data);
            if (data.MsgType == "OK")
            {
                if (model.MessageState != "D")
                {
                    var notificationReceivers = _messageService.PrivateMessageNotificationCount(_user.UserId, model.RecipientsXml);

                    if (notificationReceivers != null && notificationReceivers.Any())
                    {
                        _messageNotifyViewService.PushPrivateMessageNotificationToClientsWithCount(notificationReceivers.ToDictionary(x => x.UserName, x => x.UnreadCount));
                        var pushMessage = "You have received a PPN message from " + _user.FirstName + " " + _user.LastName;

                        var customData = new JObject
                        {
                                                                    {"Module", "Message"},
                                                                    {"Action", "Inbox"},
                                                                    {"MessageGUID",data.ReturnPrimaryGUID}};

                        _pushNotificationSender.SendNotificationToDevice(notificationReceivers.Select(x => x.UserId).ToArray(), pushMessage, customData);
                        var userNameList = notificationReceivers.Select(item => item.UserName).ToList();
                        //todo need to add new condition on PrivateMessageSendModel -- Send Message and Email
                        if (model.SendMessageAndMail != null && model.SendMessageAndMail == true)
                        {
                            var listemail = _userInfoService.Queryable().Where(x => userNameList.Contains(x.UserName)).Select(x => new UserIdEmail()
                            {
                                UserId = x.UserId,
                                UserEmail = x.UserEmail
                            }).ToList();
                            var userGuardiansOfReceivers = _guardianViewModelService.GetNotifiableGuardians(listemail.Select(x => x.UserId).ToList());

                            foreach (var item in listemail)
                            {
                                var toEmail = item.UserEmail;
                                var cc = string.Empty;
                                if (userGuardiansOfReceivers.Any() && userGuardiansOfReceivers.Any(x => x.UserId == item.UserId))
                                {
                                    cc = string.Join(";", userGuardiansOfReceivers.Where(x => x.UserId == item.UserId).Select(x => x.Email).ToArray());
                                }
                                var queuedEmail = new QueuedEmail
                                {
                                    AttachmentFileName = null,
                                    AttachmentFilePath = null,
                                    Bcc = null,
                                    Body = model.Text,
                                    Subject = model.Subject,
                                    CC = cc,
                                    CreatedOnUtc = DateTime.UtcNow
                                };
                                //  if (emailAccount != null) 
                                queuedEmail.EmailAccountId = 1;// todo: need to work on this section // emailAccount.Id;
                                queuedEmail.From = _user.UserEmail;
                                queuedEmail.FromName = _user.FirstName + " " + _user.LastName;
                                queuedEmail.Priority = 20;
                                queuedEmail.ReplyTo = null;
                                queuedEmail.ReplyToName = null;
                                //queuedEmail.SentOnUtc = null,
                                queuedEmail.SentTries = 0;
                                queuedEmail.To = toEmail;
                                queuedEmail.ToName = "";
                                if (model.OrganizationId > 0)
                                {
                                    queuedEmail.OrganizationId = model.OrganizationId;
                                }
                                _queuedEmailService.InsertQueuedEmail(queuedEmail, _user.UserId, model.OrganizationId);
                            }
                            _unitOfWorkAsync.SaveChanges();
                        }
                    }
                }
                dynamic response = new ExpandoObject();
                response.Message = "success";
                //data.ReturnPrimaryId
                return Ok(response);
            }
            ModelState.AddModelError("", data.MsgText);
            return BadRequest(ModelState);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(model)));
                ErrorSignal.FromCurrentContext().Raise(ex);
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                return BadRequest(ModelState);
            }
        }

        [HttpGet]
        [Route("GetTeamAndIndividual")]
        public async Task<IHttpActionResult> GetTeamAndIndividual()
        {
            try
            {
                _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var filterParams = ControllerContext.Request.GetQueryNameValuePairs();
                var keyValuePairs = filterParams as IList<KeyValuePair<string, string>> ?? filterParams.ToList();

                string searchText = keyValuePairs.SingleOrDefault(x => x.Key == "filter.filters[0].value").Value;

                if (string.IsNullOrEmpty(searchText))
                {
                    searchText = keyValuePairs.SingleOrDefault(x => x.Key == "searchText").Value;
                }

                var orgId = keyValuePairs.SingleOrDefault(x => x.Key == "orgId").Value;
                var draftGuid = keyValuePairs.SingleOrDefault(x => x.Key == "draftGuid").Value;

                var data = _messageService.GetTeamAndIndividual(_user.UserId, int.Parse(orgId), searchText);
                return Ok(data);
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", CommonHelper.ExceptionMessage());
                ErrorSignal.FromCurrentContext().Raise(ex);
                return BadRequest(ModelState);
            }
        }

        [HttpGet]
        [Route("GetTeamAndIndividualWithFilter")]
        [CacheOutput(ClientTimeSpan = 90)]
        public HttpResponseMessage GetTeamAndIndividualWithFilter([FromUri] TeamAndIndividualInputViewModel param)
        {
            try
            {
              var model = new TeamAndIndividualInputModel
                {
                    AgeGroupIdArray = param.AgeGroupIdArray,
                    BirthDateFrom = param.BirthDateFrom,
                    BirthDateTo = param.BirthDateTo,
                    GraduationYearArray = param.GraduationYearArray,
                    IncludeAllOrgPlayers = !param.FromCurrentSeasonOnly,
                    OrganizationId = param.OrgId,
                    PageNumber = param.Page == 0 ? 1 : param.Page,
                    PageSize = param.PageSize == 0 ? 10 : param.PageSize,
                    SearchText = param.SearchText,
                    SeasonId = param.SeasonId,
                    PositionArray = param.PositionArray,
                    ShowAll = param.ShowAll ?? false,
                    Type = param.Type,
                    UserId = CommonHelper.ReqUserId(),
                    RootUrl = CommonHelper.GetApiRootUrl()
                };

                var data = _messageService.GetTeamAndIndividual(model);
                var returnModel = new CommonResponseModel { IsError = false };
                returnModel.Data = data;
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new CommonResponseModel { IsError = true, Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }

        [HttpPost]
        [Route("DeleteInboxMessage")]
        public async Task<IHttpActionResult> DeleteInboxMessage(PrivateMessageInboxDeleteModel model)
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgText, msgType;
            _messageService.DeleteInboxMessage(model.MessageGuidsXml, _user.UserId, out msgText, out msgType);
            if (msgType == "OK")
            {
                dynamic response = new ExpandoObject();
                response.Message = "success";
                return Ok(response);
            }
            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }

        [HttpPost]
        [Route("DeletePrivateMessage")]
        public async Task<IHttpActionResult> DeletePrivateMessage(PrivateMessageInboxDeleteModel model)
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);

            string msgText, msgType;
            try
            {
                foreach (var item in model.MessageGuid)
                {
                    var data = _messageService.GetMessageAttachedFilePath(Guid.Parse(item), _user.UserId);
                    if (data.Count > 0)
                    {
                        foreach (var itm in data)
                        {
                            string msgTxt, msgTpe;
                            _messageService.DeleteMessageAttechement(itm.FileGuid, Guid.Parse(item), _user.UserId, out msgTxt, out msgTpe);
                            if (msgTpe == "OK")
                            {
                                var path = HttpContext.Current.Server.MapPath("~/" + itm.FilePath);

                                if (File.Exists(path))
                                {
                                    File.Delete(path);
                                }
                            }
                        }
                    }
                }

                _messageService.DeletePrivateMessage(model.MessageGuidsXml, _user.UserId, out msgText, out msgType);

            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", ex.Message);
                return BadRequest(ModelState);
            }

            dynamic response = new ExpandoObject();
            response.Message = "success";
            return Ok(response);
        }

        [HttpGet]
        [Route("GetUnreadMessageCount")]
        public async Task<IHttpActionResult> GetUnreadMessageCount()
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var recipientsXml = string.Format("<Invitees><Invitee><InviteeId>{0}</InviteeId><InviteeType>I</InviteeType></Invitee></Invitees>", _user.UserId);
            var data = _messageService.PrivateMessageNotificationCount(_user.UserId, recipientsXml);
            return Ok(data.SingleOrDefault());
        }

        [HttpPost]
        [Route("MarkMessageAsRead")]
        public async Task<IHttpActionResult> MarkMessageAsRead(MessageGuidsModel model)
        {
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgText, msgType = "";
            _messageService.MarkPrivateMessageAsRead(model.MessageGuidsXml, user.UserId, model.MarkRead, out msgText, out msgType);
            _unitOfWorkAsync.SaveChanges();

            if (msgType == "OK")
            {
                var messageCount = _messageService.PrivateMessageCount(user.UserId);

                if (messageCount != null)
                {
                    var count = new Dictionary<string, int>();
                    count.Add(messageCount.UserName, messageCount.UnreadCount);
                    _messageNotifyViewService.PushPrivateMessageNotificationToClientsWithCount(count);
                }
                dynamic response = new ExpandoObject();
                response.Message = "success";
                return Ok(response);
            }

            ModelState.AddModelError("", msgText);
            return BadRequest(ModelState);
        }

        [HttpGet]
        [Authorize]
        [Route("GetPlayersByFiltering")]
        public async Task<HttpResponseMessage> GetPlayersByFiltering()
        {
            try
            {
                _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
                var filterParams = ControllerContext.Request.GetQueryNameValuePairs();
                var keyValuePairs = filterParams as IList<KeyValuePair<string, string>> ?? filterParams.ToList();

                var contractStatusId = keyValuePairs.SingleOrDefault(x => x.Key == "ContractStatusId").Value ?? "0";
                var orgId = keyValuePairs.SingleOrDefault(x => x.Key == "OrgId").Value ?? "0";
                var searchText = keyValuePairs.SingleOrDefault(x => x.Key == "SearchText").Value;
                var page = keyValuePairs.SingleOrDefault(x => x.Key == "Page").Value;
                var pageNumber = 1;
                if (!int.TryParse(page, out pageNumber))
                    pageNumber = 1;
                var size = keyValuePairs.SingleOrDefault(x => x.Key == "PageSize").Value;
                var pageSize = 20;
                if (!int.TryParse(size, out pageSize))
                    pageSize = 20;
                var data = _messageService.GetPlayersByFiltering(_user.UserId, int.Parse(contractStatusId), int.Parse(orgId), searchText, pageNumber, pageSize);
                var returnModel = new CommonResponseModel { IsError = false };
                returnModel.Data = data;
                return Request.CreateResponse(HttpStatusCode.OK, returnModel);
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                var errorResult = new CommonResponseModel { IsError = true, Message = new List<KeyValue> { new KeyValue { Key = "", Value = CommonHelper.ExceptionMessage() } } };
                return Request.CreateResponse(HttpStatusCode.BadRequest, errorResult);
            }
        }

        [HttpPost]
        [Route("SaveMessageSignature")]
        public async Task<HttpResponseMessage> SaveMessageSignature(MessageSignatureViewModel model)
        {
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            string msgText, msgType = "";
            _messageService.SaveMessageSignature(model.Signature, user.UserId, model.UseSignature, model.OrganizationId,
                out msgText, out msgType);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue>() };
            if (msgType == "OK")
            {
                return Request.CreateResponse(HttpStatusCode.OK, outputModel);
            }

            return Request.CreateResponse(HttpStatusCode.BadRequest, outputModel);
        }

        [HttpGet]
        [Route("GetMessageSignature/{organizationId}")]
        public async Task<HttpResponseMessage> GetMessageSignature(int? organizationId)
        {
            var user = await Startup.UserManagerFactory().FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _messageService.GetMessageSignature(user.UserId, organizationId);
            var outputModel = new CommonResponseModel { Message = new List<KeyValue>(), Data = data };
            return Request.CreateResponse(HttpStatusCode.OK, outputModel);

        }



        /// <summary>
        /// Action is used to send user profile to Recruiting coach
        /// Also used to save message as draft  
        /// </summary>
        /// <returns>HTTP Response</returns>
        [HttpPost]
        [Route("SendUserProfileToEmail")]
        public async Task<HttpResponseMessage> SendUserProfileToEmail(SendUserProfileToEmailViewModel model)
        {

            if (model == null)
            {
                ModelState.AddModelError("", "Please Review your form");
                var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            if (model.RecruitingCoach == null || model.RecruitingCoach.Any() == false)
            {
                ModelState.AddModelError("", "Please select one or more recruiting coach ");
            }
            if (model.Members == null || model.Members.Any() == false)
            {
                ModelState.AddModelError("", "Please select one or more players ");
            }
            var modelStateErrors = ModelState.Any(n => n.Value.Errors.Count > 0);
            if (!ModelState.IsValid || modelStateErrors)
            {
                var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }

            var recruitingEmailUpdateInput = new RecruitingEmailUpdateInput();
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            recruitingEmailUpdateInput.EmailAttachment = model.MembersXML;
            recruitingEmailUpdateInput.EmailSubject = model.Subject;
            recruitingEmailUpdateInput.EmailText = model.Text;
            recruitingEmailUpdateInput.OrganizationId = model.OrganizationId;
            recruitingEmailUpdateInput.RequestingUserId = _user.UserId;
            recruitingEmailUpdateInput.ToCoachIds = string.Join(",", model.RecruitingCoach);
            if (model.IsPreviewMessage != true)
            {
                _recruitingCoachService.RecruitingEmailUpdate(ref recruitingEmailUpdateInput);
                if (recruitingEmailUpdateInput.MsgType != "OK")
                {
                    ModelState.AddModelError("", "Please Review your form");
                    var response = new CommonResponseModel
                    {
                        Message = CommonHelper.GetModelStateError(ModelState),
                        IsError = true
                    };
                    return Request.CreateResponse(HttpStatusCode.BadRequest, response);
                }
            }


            var inputmodel = new SendUserProfileToEmailInputModel
            {
                MemberListXML = model.MembersXML,
                OrganizationId = model.OrganizationId,
                RequestingUserId = _user.UserId,
                RootURL = UtilityHelpers.GetAppSettings("ApiURL")
            };
            var inputModel = new OrgInfoGetInput();
            inputModel.OrganizationId = Convert.ToInt32(model.OrganizationId);
            inputModel.IsSystemRequest = true;
            //var orginfo = //_organizationInfoService.GetById(model.OrganizationId);

            var orginfo = _organizationInfoService.GetOrgInfo(inputModel).FirstOrDefault();

            var recruitingCoach = _recruitingCoachService.Queryable().Where(x => model.RecruitingCoach.Contains(x.RecruitingCoachId)
                && x.OrganizationId == model.OrganizationId).Select(x => x.Email).ToList();
            //var sb = new StringBuilder();
            //sb.Append("<br/><br/><table cellpadding='1' class='orginfomail'><tr>");
            //if (!string.IsNullOrEmpty(orginfo.ProfilePhoto))
            //    sb.Append("<td><img  alt='" + orginfo.OrganizationName +"' src='"+UtilityHelpers.GetAppSettings("ApiURL")+orginfo.ProfilePhoto+"' style='width:50px' /></td>");
            //sb.Append("<td><h2>"+orginfo.OrganizationName+"</h2></td></tr></table><p><b>"+_user.FirstName+" "+_user.LastName+"</b></p>");
            //sb.Append("<br><table cellpadding='10'  style='border:1px solid #e9e9e9'><thead><tr>" +
            //          "<th width='20px;' align='left' style='background-color:#e9e9e9'>SN.</th><th width='45px' align='left' style='background-color:#e9e9e9'></th><th align='left' style='background-color:#e9e9e9'>Name</th><th align='left' style='background-color:#e9e9e9'>Date of Birth</th><th align='left' style='background-color:#e9e9e9'>Grad Year</th><th align='left' style='background-color:#e9e9e9'>Position</th><th align='left' style='background-color:#e9e9e9'>Notes</th></tr></thead><tbody>");

            var data = _messageService.GetSendUserProfileToEmailList(inputmodel);

            //var count = 1;
            //var weburl = WebConfigurationManager.AppSettings["WebURL"];


            var recruitingEmailModel = new RecruitingPlayersConnectEmailModel
            {
                Profile = data.Where(x => x.UserType == "PL").ToList(),
                OrgSportsId = orginfo.SportsId,
                OrganizationName = orginfo.OrganizationName,
                OrganizationTypeLookupName = orginfo.OrganizationTypeLookupName,
                OrganizationProfilePhoto = orginfo.ProfilePhoto,
                OrganizationId = orginfo.OrganizationId,
                MessageText = model.Text,
                DisplayFields = model.DisplayFields,
                OrgSportsName = model.OrgSportsName
            };
            var templateBody = CommonHelper.RenderPartial("~/Views/EmailTemplates/Common/RecruitingPlayersConnect.cshtml", recruitingEmailModel);
            if (model.IsPreviewMessage == true)
            {
                var response = new CommonResponseModel
                {
                    Data = templateBody,
                    IsError = false,
                    MsgCode = "PRE"
                };
                return Request.CreateResponse(HttpStatusCode.OK, response);
            }
            //_queuedEmailService.SendEmailForReservation(emailResponseModel, "ReservationCancel", templateBody, CommonHelper.PpnAdminBcc());

            //foreach (var item in data.Where(x=>x.UserType=="PL"))
            //{
            //    if (string.IsNullOrEmpty(item.UserProfileImage))
            //        item.UserProfileImage = weburl + "/Content/images/dummy-profile-img.png";
            //    var fullname = item.FirstName + " " + item.LastName;
            //    var url = weburl + "/playerprofile?id=" + item.UserGUID + "&orgid=" + item.OrganizationId + "&sportsId=" + item.OrgSportsId+"&orgtype="+orginfo.OrganizationTypeLookupName;
            //    if (item.UserType == "CO")
            //        url = weburl + "/coachprofile?id=" + item.UserGUID + "&orgid=" + item.OrganizationId + "&sportsId=" + item.OrgSportsId;
            //    sb.Append("<tr>");
            //    sb.Append("<td>" + count + "</td>");
            //    sb.Append("<td><a target='_blank' href='" + url + "'><img width='45' src='" + item.UserProfileImage + "' alt='" + fullname + "' /></a></td>");
            //    sb.Append("<td><a target='_blank' href='" + url + "'>" + fullname + "</a></td>");
            //    sb.Append("<td>" + item.Birthdate + "</td>");
            //    sb.Append("<td>" + item.GraduationYear + "</td>");
            //    sb.Append("<td>" + item.Position + "</td>");
            //    sb.Append("<td>" + item.Notes + "</td>");
            //    sb.Append("</tr>");
            //    count++;

            //}
            //sb.Append("</tbody></table>");
            //var body = "<p>" +model.Text +"</p>"+ sb.ToString();
            // template.Body = template.Body.Replace("%Body%", sb.ToString());
            //  template.Body = template.Body.Replace("%ORGNAME%", "");
            var queuedEmail = new QueuedEmail
            {
                AttachmentFileName = null,
                AttachmentFilePath = null,
                Bcc = null,
                Body = templateBody,
                Subject = model.Subject,
                CC = null,
                CreatedOnUtc = DateTime.UtcNow

            };
            queuedEmail.EmailAccountId = 1; // todo: need to work on this section // emailAccount.Id;
            queuedEmail.From = _user.UserEmail;
            queuedEmail.FromName = _user.FirstName + " " + _user.LastName;
            queuedEmail.Priority = 20;
            queuedEmail.ReplyTo = null;
            queuedEmail.ReplyToName = null;
            queuedEmail.SentTries = 0;
            // queuedEmail.Bcc = string.Join(";", recruitingCoach);
            queuedEmail.ToName = "";
            foreach (var item in recruitingCoach)
            {
                queuedEmail.To = item;
                _queuedEmailService.InsertQueuedEmail(queuedEmail, _user.UserId, model.OrganizationId);
                _unitOfWorkAsync.SaveChanges();
            }

            var retunresponse = new CommonResponseModel { IsError = false };
            return Request.CreateResponse(HttpStatusCode.OK, retunresponse);
        }

        [HttpGet]
        [Route("RecruitingEmail")]
        public async Task<HttpResponseMessage> RecruitingEmail([FromUri]CommonOrgBasicTimeZonePagingViewModel model)
        {
            if (model == null)
            {
                ModelState.AddModelError("", "Invalid Request");
            }
            var modelStateErrors = ModelState.Any(n => n.Value.Errors.Count > 0);
            if (!ModelState.IsValid || modelStateErrors)
            {
                var response = new CommonResponseModel { Message = CommonHelper.GetModelStateError(ModelState), IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, response);
            }
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new CommonOrgBasicTimeZonePagingInputModel();
            inputmodel.TimeZoneIdentifier = model.TimeZoneIdentifier;
            inputmodel.OrganizationId = model.OrganizationId;
            inputmodel.PageNumber = model.PageNumber;
            inputmodel.PageSize = model.PageSize;
            inputmodel.RequestingUserId = _user.UserId;
            inputmodel.ShowAll = model.ShowAll;

            var data = _recruitingCoachService.RecruitingEmailsGet(inputmodel);
            var retunresponse = new CommonResponseModel { IsError = false };
            retunresponse.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, retunresponse);

        }

        [HttpGet]
        [Route("RecruitingEmailDetail/{id}/{timeZoneIdentifier}")]
        public async Task<HttpResponseMessage> RecruitingEmailDetail(int id, string timeZoneIdentifier)
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _recruitingCoachService.RecruitingEmailDetail(id, _user.UserId, timeZoneIdentifier);
            var retunresponse = new CommonResponseModel { IsError = false };
            retunresponse.Data = data;
            return Request.CreateResponse(HttpStatusCode.OK, retunresponse);

        }


        [HttpGet]
        [Route("GetFile/{guid}")]
        public async Task<HttpResponseMessage> GetFile(Guid guid)
        {
            var userId = CommonHelper.ReqUserId();
            string msgType = string.Empty, msgText = string.Empty;
            var data = _messageService.GetMessageAttachmentDetail(guid, userId, ref msgType, ref msgText);
            if (msgType == "ERROR")
            {
                var returndata = new CommonResponseModel { Message = new List<KeyValue> { new KeyValue { Key = "", Value = msgText } }, IsError = true };
                return Request.CreateResponse(HttpStatusCode.BadRequest, returndata);
            }

            if (data != null)
            {
                var path = HttpContext.Current.Server.MapPath(data.FilePath);
                var result = new HttpResponseMessage(HttpStatusCode.OK);
                var stream = new FileStream(path, FileMode.Open);
                result.Content = new StreamContent(stream);
                result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("Attachment")
                {
                    FileName = Path.GetFileName(data.FileName)
                };
                result.Content.Headers.ContentType =
                    new MediaTypeHeaderValue("application/octet-stream");
                return result;
            }
            return Request.CreateResponse(HttpStatusCode.NotFound, "The document does not exist or you do not have sufficient permission to access it.");

        }

        [HttpGet]
        [Route("GetUnreadCountOfChatNotifAndMessage")]
        public async Task<IHttpActionResult> GetUnreadCountOfChatNotifAndMessage()
        {
            _user = await _userManager.FindByNameAsync(Thread.CurrentPrincipal.Identity.Name);
            var data = _messageService.GetUnreadCountOfChatNotifAndMessage(_user.UserId);
            return Ok(data);
        }
    }
}
