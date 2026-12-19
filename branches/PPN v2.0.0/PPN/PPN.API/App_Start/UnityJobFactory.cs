using System;
using Microsoft.Practices.Unity;
using Quartz;
using Quartz.Spi;
using PPN.API.Helper;

namespace PPN.API.App_Start
{
    public class PPNUnityJobFactory : IJobFactory
    {
        // Castle Windsor conatainer locator
        readonly IUnityContainer container;
        public PPNUnityJobFactory(IUnityContainer container)
        {
            this.container = container;
        }
        public IJob NewJob(TriggerFiredBundle bundle, IScheduler scheduler)
        {
            try
            {
                IJobDetail jobDetail = bundle.JobDetail;
                Type jobType = jobDetail.JobType;

                // Return job that is registrated in container
                return (IJob)container.Resolve(jobType);
            }
            catch (Exception e)
            {
                SchedulerException se = new SchedulerException(
                                        "Problem instantiating class", e);
                var error = "";
                if(e.InnerException!=null)
                {
                    error = e.InnerException.ToString();
                }
                else if(e.Message!=null)
                {
                    error = e.Message.ToString();
                }
                LogWriter.WriteLogToFile("QueuedEmailException.txt", error);
                throw se;
            }
        }
        /// <summary>
        /// Return job
        /// </summary>
        /// <param name="job">Job instance</param>
        public void ReturnJob(IJob job)
        {
        }
    }
}