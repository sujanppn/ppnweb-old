using System;
using System.Linq;
using PPN.Entities.Models.Notification;
using PPN.Service.Organization;
using Repository.Pattern.Repositories;
using Service.Pattern;
using CodeFirstStoredProcs;
using System.Data.SqlClient;
using PPN.Entities;

namespace PPN.Service.Notification
{

  /* public interface IMessageTemplateSpService
   {
       MessageTemplateSpModel GetMessageTemplateByName(string name, int orgId = 0);

   }
   public class MessageTemplateSpService : IMessageTemplateSpService
   {
       private readonly PPNContextSp _ppnStoredProcs;
       public MessageTemplateSpService()
       {
           _ppnStoredProcs = new PPNContextSp();
       }
       public MessageTemplateSpModel GetMessageTemplateByName(string templateName, int organizationId = 0)
       {
           var sp = new StoredProc("[sp.MessageTemplate.Get]", typeof(MessageTemplateSpModel));
           var p = new SqlParameter[2];
           p[0] = new SqlParameter("@OrganizationId", organizationId);
           p[1] = new SqlParameter("@TemplateName", templateName);
           var rl = _ppnStoredProcs.ExecSp(sp, p);
           return rl.ToList<MessageTemplateSpModel>().FirstOrDefault();
       }
   }*/
    
    public interface IMessageTemplateService : IService<MessageTemplate>
    {
        MessageTemplate GetMessageTemplateByName(string name, int orgId = 0);
    }

    public class MessageTemplateService : Service<MessageTemplate>, IMessageTemplateService
    {
        private readonly IOrgEmailAccountService _orgEmailAccountService;
        public MessageTemplateService(IRepositoryAsync<MessageTemplate> repository, IOrgEmailAccountService orgEmailAccountService)
            : base(repository)
        {
            _orgEmailAccountService = orgEmailAccountService;
        }

        public MessageTemplate GetMessageTemplateByName(string name, int orgId = 0)
        {
            EmailAccount emailAccount = null;

            MessageTemplate retrunModel;
            if (orgId != 0)
            {
                var orgEmailAccount = _orgEmailAccountService.GetEmailAccountOfOrg(orgId);
                if (orgEmailAccount != null)
                {
                    emailAccount = orgEmailAccount.EmailAccount;
                }
            }

            var template = Query(x => x.Name == name);

            if (emailAccount == null)
            {

                retrunModel = template.Include(x => x.EmailAccount).Select().FirstOrDefault();
            }
            else
            {
                var templateWithOrgAccount = template.Select().FirstOrDefault();
                if (templateWithOrgAccount != null)
                    templateWithOrgAccount.EmailAccount = emailAccount;
                retrunModel = templateWithOrgAccount;
            }
            
            if (retrunModel != null && !String.IsNullOrEmpty(retrunModel.Body))
            {
                if (retrunModel.Body.Contains("%PPNAddressTemplate%"))
                {
                    var pPnAddressTemplate = Query(x => x.Name == "PPNAddressTemplate").Select().FirstOrDefault();
                    retrunModel.Body = retrunModel.Body.Replace("%PPNAddressTemplate%",
                        pPnAddressTemplate != null ? pPnAddressTemplate.Body : "");
                }

                if (retrunModel.Body.Contains("%POWEREDBY%"))
                {
                    var pPnAddressTemplate = Query(x => x.Name == "PPNPoweredBy").Select().FirstOrDefault();
                    retrunModel.Body = retrunModel.Body.Replace("%POWEREDBY%",
                   pPnAddressTemplate != null ? pPnAddressTemplate.Body : "");
                }
            }
            return retrunModel;
        }
    }
}
