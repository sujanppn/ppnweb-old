using PPN.API.Helper;
using System;
using System.Text;
using System.Web.Configuration;
using System.Web.Http.ExceptionHandling;

namespace PPN.API.ExceptionHandling
{
    public class GenericExceptionHandler : ExceptionHandler
    {
        public override void Handle(ExceptionHandlerContext context)
        {
            try
            {
                context.Result = new InternalServerErrorResult(CommonHelper.ExceptionMessage(),
               Encoding.UTF8, context.Request, "PPNSports");

                
            }
            catch (Exception)
            {
                
                 context.Result = new InternalServerErrorResult(
                "An unhandled exception occurred. Please check the log for more information :(",
                Encoding.UTF8, context.Request, "PPNSports");
            }
           
        }


    }
}

