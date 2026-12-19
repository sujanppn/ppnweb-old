using Microsoft.Practices.Unity;
using Microsoft.Practices.Unity.Mvc;
using PPN.API;
using PPN.API.App_Start;
using PPN.API.Helper;
using PPN.API.Job;
using Quartz;
using Quartz.Unity;
using System;
using System.Configuration;
using System.Linq;
using System.Web.Mvc;
using WebActivatorEx;

[assembly: PreApplicationStartMethod(typeof(UnityWebActivator), "Start")]
[assembly: ApplicationShutdownMethod(typeof(UnityWebActivator), "Shutdown")]

namespace PPN.API
{
    /// <summary>Provides the bootstrapping for integrating Unity with ASP.NET MVC.</summary>
    public static class UnityWebActivator
    {
        /// <summary>Integrates Unity when the application starts.</summary>
        public static void Start()
        {
            var container = UnityConfig.GetConfiguredContainer();
            FilterProviders.Providers.Remove(FilterProviders.Providers.OfType<FilterAttributeFilterProvider>().First());
            FilterProviders.Providers.Add(new UnityFilterAttributeFilterProvider(container));
            DependencyResolver.SetResolver(new UnityDependencyResolver(container));
            container.AddNewExtension<QuartzUnityExtension>();
            var scheduler = container.Resolve<IScheduler>();
            // TODO: Uncomment if you want to use PerRequestLifetimeManager
            //Microsoft.Web.Infrastructure.DynamicModuleHelper.DynamicModuleUtility.RegisterModule(typeof(UnityPerRequestHttpModule));
            EventMetaReminder(scheduler);
            OrgSeasonExpireReminder(scheduler);

            EmailQueueJobs(scheduler);
            ReservationConfirmationReminder(scheduler);
            ReservationPaymentConfirmation(scheduler);
            OrgMembershipBillTobeGeneratedJob(scheduler);
            OrgMembershipBillAutoCaptureAndDueNotify(scheduler);
            PPNActiveUsersDailyLogJob(scheduler);

            OrgMembershipAutoRenewMembershipEndDate(scheduler);

            OrgLicenseBillTobeRenewedJob(scheduler);
            OrgLicenseBillAutoCaptureAndDueNotifyJob(scheduler);
            OrgLicenseAdvanceImplementToCurrnetLicenseJob(scheduler);
            //OrgLicenseTobeDowngradeJob(scheduler);
            //OrgLicenseDowngradeJob(scheduler);
            scheduler.JobFactory = new PPNUnityJobFactory(container);
        }
        private static void ReservationConfirmationReminder(IScheduler scheduler)
        {
            scheduler.Start();
            var reservationJob = JobBuilder.Create<ReservationConfirmationReminderJob>().WithIdentity("ReservationConfirmation")
                .Build();
            var trigger = TriggerBuilder.Create().WithIdentity("ReservationConfirmation")
           // .WithSimpleSchedule(x => x.WithIntervalInMinutes(10).RepeatForever()).Build();
           .WithSimpleSchedule(x => x.WithIntervalInMinutes(10).RepeatForever()).Build();
            scheduler.ScheduleJob(reservationJob, trigger);
            scheduler.Start();
        }
        private static void ReservationPaymentConfirmation(IScheduler scheduler)
        {
            scheduler.Start();
            var reservationJob = JobBuilder.Create<ReservationPaymentJob>().WithIdentity("ReservationPayment").Build();
            var trigger = TriggerBuilder.Create().WithIdentity("ReservationPayment")
            .WithSimpleSchedule(x => x.WithIntervalInMinutes(10).RepeatForever()).Build();
            scheduler.ScheduleJob(reservationJob, trigger);
            scheduler.Start();
        }
        public static void EmailQueueJobs(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<SendQueueEmailJob>().WithIdentity("TriggerEchoJob").Build();
            var trigger = TriggerBuilder.Create().WithIdentity("TriggerEchoJob")
            .WithSimpleSchedule(x => x
              // .WithIntervalInMinutes(100)
              .WithIntervalInSeconds(30).RepeatForever()).Build();
            sched.ScheduleJob(job, trigger);
            sched.Start();

        }
        /// <summary>
        /// </summary>
        /// <param name="sched"></param>
        public static void SurveyReminderToday(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<SurveyReminderTodayJob>()
            .WithIdentity("SurveyReminderToday")
            .Build();
            var trigger = TriggerBuilder.Create().WithIdentity("SurveyReminderToday")
            .WithSimpleSchedule(x => x.WithIntervalInSeconds(10).RepeatForever()).Build();
            sched.ScheduleJob(job, trigger);
            sched.Start();
        }
        /// <summary>
        /// 
        /// </summary>
        /// <param name="sched"></param>
        public static void SurveyReminderYesterday(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<SurveyReminderYesterdayJob>().WithIdentity("SurveyReminderYesterday").Build();
            var trigger = TriggerBuilder.Create().WithIdentity("SurveyReminderYesterday")
            .WithSimpleSchedule(x => x.WithIntervalInHours(4).RepeatForever()).Build();
            sched.ScheduleJob(job, trigger);
            sched.Start();
        }


        public static void OrgSeasonExpireReminder(IScheduler sched)
        {

            sched.Start();
            var job = JobBuilder.Create<OrgSeasonExpireReminderJob>()
            .WithIdentity("OrgSeasonExpireReminderJob").Build();

            //var timeHr = ConfigurationManager.AppSettings["OrgSeasonExpireReminderJobTimeHr"];
            //var timeMin = ConfigurationManager.AppSettings["OrgSeasonExpireReminderJobTimeMin"];

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("c")
            //    .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
            //    .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(Convert.ToInt32(timeHr), Convert.ToInt32(timeMin)))
            //    .InTimeZone(TimeZoneInfo.Utc))
            //    .Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("c")
               .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
               .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(5, 0))
               .InTimeZone(TimeZoneInfo.Utc))
               .Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgSeasonExpireReminderJob").
            //   WithSimpleSchedule(x => x.WithIntervalInMinutes(2).RepeatForever()).Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();
        }


        public static void EventMetaReminder(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<EventMetaReminderJob>().WithIdentity("EventMetaReminderJob").Build();
            var trigger = TriggerBuilder.Create().WithIdentity("EventMetaReminderJob").WithSimpleSchedule(x => x.WithIntervalInMinutes(8).RepeatForever()).Build();
            sched.ScheduleJob(job, trigger);
            sched.Start();
        }
        public static void OrgLicenseBillTobeRenewedJob(IScheduler sched)
        {

            sched.Start();
            var job = JobBuilder.Create<OrgLicenseBillTobeRenewedJob>()
            .WithIdentity("OrgLicenseBillTobeRenewedJob").Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseBillTobeRenewedJob")
                .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
                .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(6, 0))
                .InTimeZone(TimeZoneInfo.Utc))
                .Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseBillTobeRenewedJob").
            //    WithSimpleSchedule(x => x.WithIntervalInMinutes(8).RepeatForever()).Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();

            const string filePath = "OrgLicenseBillToBeRenewed.txt";
            var customText = string.Format("OrgLicenseBillTobeRenewedJob job started at: {0}", DateTime.UtcNow);
            LogWriter.WriteLogToFile(filePath, customText);
        }
        public static void OrgLicenseBillAutoCaptureAndDueNotifyJob(IScheduler sched)
        {

            sched.Start();
            var job = JobBuilder.Create<OrgLicenseBillAutoCaptureAndDueNotifyJob>()
            .WithIdentity("OrgLicenseBillAutoCaptureAndDueNotifyJob").Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseBillAutoCaptureAndDueNotifyJob").
            //    WithSimpleSchedule(x => x.WithIntervalInMinutes(8).RepeatForever()).Build();
            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseBillAutoCaptureAndDueNotifyJob")
                .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
                .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(6, 30))
                .InTimeZone(TimeZoneInfo.Utc))
                .Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();

            const string filePath = "OrgLicenseBillToBeRenewed.txt";
            var customText = string.Format("OrgLicenseBillAutoCaptureAndDueNotifyJob job started at: {0}", DateTime.UtcNow);
            LogWriter.WriteLogToFile(filePath, customText);
        }



       


        public static void OrgLicenseAdvanceImplementToCurrnetLicenseJob(IScheduler sched)
        {

            sched.Start();
            var job = JobBuilder.Create<OrgLicenseAdvanceImplementToCurrnetLicenseJob>()
            .WithIdentity("OrgLicenseAdvanceImplementToCurrnetLicenseJob").Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseAdvanceImplementCurrnetLicenseJob").
            //    WithSimpleSchedule(x => x.WithIntervalInMinutes(8).RepeatForever()).Build();
            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseAdvanceImplementToCurrnetLicenseJob")
                .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
                .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(6, 30))
                .InTimeZone(TimeZoneInfo.Utc))
                .Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();

            const string filePath = "OrgLicenseAdvanceImplementToCurrnetLicense.txt";
            var customText = string.Format("OrgLicenseAdvanceImplementToCurrnetLicense job started at: {0}", DateTime.UtcNow);
            LogWriter.WriteLogToFile(filePath, customText);
        }



        //public static void OrgLicenseDowngradeJob(IScheduler sched)
        //{
        //    sched.Start();
        //    var job = JobBuilder.Create<OrgLicenseDowngradeToBasicJob>().WithIdentity("OrgLicenseDowngradeJob").Build();
        //    var trigger = TriggerBuilder.Create().WithIdentity("OrgLicenseDowngradeJob").WithSimpleSchedule(x => x.WithIntervalInMinutes(8).RepeatForever()).Build();
        //    sched.ScheduleJob(job, trigger);
        //    sched.Start();
        //}
        public static void OrgMembershipBillTobeGeneratedJob(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<OrgMembershipBillTobeGeneratedJob>()
            .WithIdentity("OrgMembershipBillTobeGeneratedJob").Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgMembershipBillTobeGeneratedJob")
              .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
              .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(5, 0))
              .InTimeZone(TimeZoneInfo.Utc))
              .Build();

            //   ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgMembershipBillTobeGeneratedJob")
            //.WithSimpleSchedule(x => x.WithIntervalInMinutes(5).RepeatForever())
            // .Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();
        }

        public static void OrgMembershipBillAutoCaptureAndDueNotify(IScheduler sched)
        {

            sched.Start();
            var job = JobBuilder.Create<OrgMembershipBillAutoCaptureAndDueNotify>()
            .WithIdentity("OrgMembershipBillAutoCaptureAndDueNotify").Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgMembershipBillAutoCaptureAndDueNotify")
            .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24).StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(5, 30))
            .InTimeZone(TimeZoneInfo.Utc)).Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();
        }

        public static void OrgMembershipAutoRenewMembershipEndDate(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<OrgMembershipAutoRenewMembershipEndDate>()
            .WithIdentity("OrgMembershipAutoRenewMembershipEndDate").Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgMembershipAutoRenewMembershipEndDate")
              .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
              .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(4, 30))
              .InTimeZone(TimeZoneInfo.Utc))
              .Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("OrgMembershipAutoRenewMembershipEndDate")
            //.WithSimpleSchedule(x => x.WithIntervalInMinutes(5).RepeatForever())
            //.Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();
        }

        public static void PPNActiveUsersDailyLogJob(IScheduler sched)
        {
            sched.Start();
            var job = JobBuilder.Create<PPNActiveUsersDailyLogJob>()
            .WithIdentity("PPNActiveUsersDailyLogJob").Build();

            ITrigger trigger = TriggerBuilder.Create().WithIdentity("PPNActiveUsersDailyLogJob")
              .WithDailyTimeIntervalSchedule(s => s.WithIntervalInHours(24)
              .StartingDailyAt(TimeOfDay.HourAndMinuteOfDay(23, 59))
              .InTimeZone(TimeZoneInfo.Utc))
              .Build();

            //ITrigger trigger = TriggerBuilder.Create().WithIdentity("PPNActiveUsersDailyLogJob")
            //.WithSimpleSchedule(x => x.WithIntervalInMinutes(5).RepeatForever())
            //.Build();

            sched.ScheduleJob(job, trigger);
            sched.Start();
        }


        /// <summary>Disposes the Unity container when the application is shut down.</summary>
        public static void Shutdown()
        {
            var container = UnityConfig.GetConfiguredContainer();
            container.Dispose();
        }
    }
}