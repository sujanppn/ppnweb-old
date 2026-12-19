using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Configuration.Provider;
using System.Linq;
using System.Text.RegularExpressions;
using NameValueCollection = System.Collections.Specialized.NameValueCollection;

namespace PPN.API.Models.Kendoui
{
    #region TimeZone
    [Serializable]
    public class DailyRecurrenceRule : RecurrenceRule
    {
        public int Interval
        {
            get
            {
                return this.rulePattern.Interval;
            }
        }

        public RecurrenceDay DaysOfWeekMask
        {
            get
            {
                return this.rulePattern.DaysOfWeekMask;
            }
            set
            {
                this.rulePattern.DaysOfWeekMask = value;
            }
        }

        private DailyRecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
            : base(info, context)
        {
        }

        public DailyRecurrenceRule(int interval, RecurrenceRange range)
            : this(interval, RecurrenceDay.EveryDay, range)
        {
        }

        public DailyRecurrenceRule(RecurrenceDay daysOfWeekMask, RecurrenceRange range)
            : this(1, daysOfWeekMask, range)
        {
        }

        private DailyRecurrenceRule(int interval, RecurrenceDay daysOfWeekMask, RecurrenceRange range)
        {
            this.rulePattern.Frequency = RecurrenceFrequency.Daily;
            this.rulePattern.Interval = interval;
            this.rulePattern.DaysOfWeekMask = ((daysOfWeekMask == RecurrenceDay.None) ? RecurrenceDay.EveryDay : daysOfWeekMask);
            this.rulePattern.DayOfMonth = 0;
            this.rulePattern.DayOrdinal = 0;
            this.rulePattern.Month = RecurrenceMonth.None;
            this.ruleRange = range;
        }

        protected override DateTime GetOccurrenceStart(int index)
        {
            return this.ruleRange.Start.Add(new TimeSpan(index * this.rulePattern.Interval, 0, 0, 0));
        }

        protected override bool MatchAdvancedPattern(DateTime start)
        {
            return base.MatchDayOfWeekMask(start);
        }
    }
    [Serializable]
    public class WeeklyRecurrenceRule : RecurrenceRule
    {
        public int Interval
        {
            get
            {
                return this.rulePattern.Interval;
            }
        }

        public RecurrenceDay DaysOfWeekMask
        {
            get
            {
                return this.rulePattern.DaysOfWeekMask;
            }
        }

        private WeeklyRecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
            : base(info, context)
        {
        }

        public WeeklyRecurrenceRule(int interval, RecurrenceDay daysOfWeekMask, RecurrenceRange range)
        {
            this.rulePattern.Frequency = RecurrenceFrequency.Weekly;
            this.rulePattern.Interval = interval;
            this.rulePattern.DaysOfWeekMask = daysOfWeekMask;
            this.rulePattern.DayOfMonth = 0;
            this.rulePattern.DayOrdinal = 0;
            this.rulePattern.Month = RecurrenceMonth.None;
            this.ruleRange = range;
        }

        public WeeklyRecurrenceRule(int interval, RecurrenceDay daysOfWeekMask, RecurrenceRange range, DayOfWeek firstDayOfWeek)
            : this(interval, daysOfWeekMask, range)
        {
            base.Pattern.FirstDayOfWeek = firstDayOfWeek;
        }

        protected override DateTime GetOccurrenceStart(int index)
        {
            return this.ruleRange.Start.Add(new TimeSpan(index, 0, 0, 0));
        }

        protected override bool MatchAdvancedPattern(DateTime start)
        {
            return this.GetWeekIndex(start) % this.rulePattern.Interval == 0 && base.MatchDayOfWeekMask(start);
        }

        private int GetWeekIndex(DateTime current)
        {
            DateTime startOfWeek = DateHelper.GetStartOfWeek(this.ruleRange.Start, this.rulePattern.FirstDayOfWeek);
            return current.Subtract(startOfWeek).Days / 7;
        }
    }
    [System.Serializable]
    public class MonthlyRecurrenceRule : RecurrenceRule
    {
        public int DayOfMonth
        {
            get
            {
                return this.rulePattern.DayOfMonth;
            }
        }

        public int DayOrdinal
        {
            get
            {
                return this.rulePattern.DayOrdinal;
            }
        }

        public RecurrenceMonth Month
        {
            get
            {
                return this.rulePattern.Month;
            }
        }

        public int Interval
        {
            get
            {
                return this.rulePattern.Interval;
            }
        }

        private MonthlyRecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
            : base(info, context)
        {
        }

        public MonthlyRecurrenceRule(int dayOfMonth, int interval, RecurrenceRange range)
            : this(dayOfMonth, interval, 0, RecurrenceDay.None, range)
        {
        }

        public MonthlyRecurrenceRule(int dayOrdinal, RecurrenceDay daysOfWeekMask, int interval, RecurrenceRange range)
            : this(0, interval, dayOrdinal, daysOfWeekMask, range)
        {
        }

        private MonthlyRecurrenceRule(int dayOfMonth, int interval, int dayOrdinal, RecurrenceDay daysOfWeekMask, RecurrenceRange range)
        {
            this.rulePattern.Frequency = RecurrenceFrequency.Monthly;
            this.rulePattern.Interval = interval;
            this.rulePattern.DaysOfWeekMask = daysOfWeekMask;
            this.rulePattern.DayOfMonth = dayOfMonth;
            this.rulePattern.DayOrdinal = dayOrdinal;
            this.rulePattern.Month = RecurrenceMonth.None;
            this.ruleRange = range;
        }

        protected override DateTime GetOccurrenceStart(int index)
        {
            return this.ruleRange.Start.AddDays((double)index);
        }

        protected override bool MatchAdvancedPattern(DateTime start)
        {
            if (this.GetMonthIndex(start) % this.rulePattern.Interval != 0)
            {
                return false;
            }
            bool flag = 0 < this.rulePattern.DayOfMonth;
            if (flag)
            {
                int day = DateHelper.GetLastDayOfMonth(start).Day;
                bool flag2 = this.rulePattern.DayOfMonth > day;
                return start.Day == (flag2 ? day : this.rulePattern.DayOfMonth);
            }
            return base.MatchDayOfWeekMask(start) && base.MatchDayOrdinal(start);
        }

        private int GetMonthIndex(DateTime start)
        {
            if (start < this.ruleRange.Start)
            {
                return 0;
            }
            int num = start.Month - this.ruleRange.Start.Month;
            int num2 = start.Year - this.ruleRange.Start.Year;
            return num + num2 * 12;
        }
    }
    [System.Serializable]
    public class YearlyRecurrenceRule : RecurrenceRule
    {
        public int DayOfMonth
        {
            get
            {
                return this.rulePattern.DayOfMonth;
            }
        }

        public int DayOrdinal
        {
            get
            {
                return this.rulePattern.DayOrdinal;
            }
        }

        public RecurrenceMonth Month
        {
            get
            {
                return this.rulePattern.Month;
            }
        }

        public RecurrenceDay DaysOfWeekMask
        {
            get
            {
                return this.rulePattern.DaysOfWeekMask;
            }
        }

        public int Interval
        {
            get
            {
                return this.rulePattern.Interval;
            }
        }

        private YearlyRecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
            : base(info, context)
        {
        }

        public YearlyRecurrenceRule(RecurrenceMonth month, int dayOfMonth, RecurrenceRange range)
            : this(month, dayOfMonth, 0, RecurrenceDay.EveryDay, range, 1)
        {
        }

        public YearlyRecurrenceRule(int dayOrdinal, RecurrenceMonth month, RecurrenceDay daysOfWeekMask, RecurrenceRange range)
            : this(month, -1, dayOrdinal, daysOfWeekMask, range, 1)
        {
        }

        public YearlyRecurrenceRule(RecurrenceMonth month, int dayOfMonth, RecurrenceRange range, int interval)
            : this(month, dayOfMonth, 0, RecurrenceDay.EveryDay, range, interval)
        {
        }

        public YearlyRecurrenceRule(int dayOrdinal, RecurrenceMonth month, RecurrenceDay daysOfWeekMask, RecurrenceRange range, int interval)
            : this(month, -1, dayOrdinal, daysOfWeekMask, range, interval)
        {
        }

        private YearlyRecurrenceRule(RecurrenceMonth month, int dayOfMonth, int dayOrdinal, RecurrenceDay daysOfWeekMask, RecurrenceRange range, int interval)
        {
            this.rulePattern.Frequency = RecurrenceFrequency.Yearly;
            this.rulePattern.Interval = interval;
            this.rulePattern.DaysOfWeekMask = daysOfWeekMask;
            this.rulePattern.DayOfMonth = dayOfMonth;
            this.rulePattern.DayOrdinal = dayOrdinal;
            this.rulePattern.Month = month;
            this.ruleRange = range;
        }

        protected override DateTime GetOccurrenceStart(int index)
        {
            int month = (int)this.rulePattern.Month;
            DateTime result = this.ruleRange.Start;
            if (result.Month != month)
            {
                int year = (result.Month < month) ? result.Year : (result.Year + this.rulePattern.Interval);
                result = new DateTime(year, month, 1, result.Hour, result.Minute, result.Second, 0, result.Kind);
            }
            if (0 < this.rulePattern.DayOfMonth)
            {
                int num = result.Year + index * this.rulePattern.Interval;
                int dayOfMonth = this.rulePattern.DayOfMonth;
                if (result.Month == month && dayOfMonth < result.Day)
                {
                    num++;
                }
                int day = DateHelper.GetLastDayOfMonth(new DateTime(num, month, 1)).Day;
                return new DateTime(num, month, Math.Min(this.rulePattern.DayOfMonth, day), result.Hour, result.Minute, result.Second, 0, result.Kind);
            }
            for (int i = 0; i < index; i++)
            {
                int year2 = result.Year + this.rulePattern.Interval;
                result = result.AddDays(1.0);
                if (result.Month != month)
                {
                    result = new DateTime(year2, month, 1, result.Hour, result.Minute, result.Second, 0, result.Kind);
                }
            }
            return result;
        }

        protected override bool MatchAdvancedPattern(DateTime start)
        {
            bool flag = 0 < this.rulePattern.DayOfMonth;
            if (flag && start.Day != this.rulePattern.DayOfMonth)
            {
                int day = DateHelper.GetLastDayOfMonth(start).Day;
                if (this.rulePattern.DayOfMonth <= day)
                {
                    return false;
                }
            }
            return base.MatchDayOfWeekMask(start) && base.MatchDayOrdinal(start);
        }
    }
    internal static class DateHelper
    {
        public static DateTime GetStartOfWeek(DateTime selectedDate, DayOfWeek weekStart)
        {
            int num = (int)selectedDate.DayOfWeek;
            int num2 = 0;
            while (num != (int)weekStart)
            {
                if (num == 0)
                {
                    num = 6;
                }
                else
                {
                    num--;
                }
                num2++;
            }
            return new DateTime(selectedDate.Subtract(TimeSpan.FromDays((double)num2)).Ticks, selectedDate.Kind);
        }

        public static DateTime GetEndOfWeek(DateTime selectedDate, DayOfWeek weekStart, int numDays)
        {
            return new DateTime(DateHelper.GetStartOfWeek(selectedDate, weekStart).AddDays((double)numDays).Ticks, selectedDate.Kind);
        }

        public static DateTime GetFirstDayOfMonth(DateTime date)
        {
            DateTime dateTime = new DateTime(date.Year, date.Month, 1);
            return new DateTime(dateTime.Ticks, date.Kind);
        }

        public static DateTime GetLastDayOfMonth(DateTime date)
        {
            DateTime dateTime = new DateTime(date.Year, date.Month, DateTime.DaysInMonth(date.Year, date.Month));
            return new DateTime(dateTime.Ticks, date.Kind);
        }

        public static DateTime GetFirstDayOfYear(DateTime date)
        {
            DateTime dateTime = new DateTime(date.Year, 1, 1);
            return new DateTime(dateTime.Ticks, date.Kind);
        }

        public static DateTime AssumeUtc(DateTime date)
        {
            return DateTime.SpecifyKind(date, DateTimeKind.Utc);
        }

        public static DateTime AssumeUnspecified(DateTime date)
        {
            return DateTime.SpecifyKind(date, DateTimeKind.Unspecified);
        }

        public static int GetWeekLength(DateTime date, DayOfWeek firstDayOfWeek, DayOfWeek lastDayOfWeek)
        {
            DateTime startOfWeek = GetStartOfWeek(date, firstDayOfWeek);
            DateTime d = startOfWeek;
            while (d.DayOfWeek != lastDayOfWeek)
            {
                d = d.AddDays(1.0);
            }
            return (int)(d - startOfWeek).TotalDays + 1;
        }

        public static DateTime GetStartOfDay(DateTime dateStart, TimeSpan effectiveDayStartTime, ITimeZoneModel model)
        {
            DateTime dateTime = dateStart.Add(effectiveDayStartTime);
            if (model.IsTransitionFrame(dateTime, dateStart))
            {
                TimeSpan ts = model.GetUtcOffset(dateTime) - model.GetUtcOffset(dateStart);
                effectiveDayStartTime = effectiveDayStartTime.Subtract(ts);
            }
            return dateStart.Add(effectiveDayStartTime);
        }
    }
    public class TimeZoneNamePair
    {
        public string Id
        {
            get;
            set;
        }

        public string DisplayName
        {
            get;
            set;
        }

        public TimeZoneNamePair()
        {
        }

        public TimeZoneNamePair(string id, string displayName)
        {
            this.Id = id;
            this.DisplayName = displayName;
        }
    }
    public abstract class TimeZoneProviderBase : ProviderBase
    {
        public const string TimeZoneIdKey = "timeZoneId";

        public ITimeZoneModel OperationTimeZone
        {
            get;
            set;
        }

        public abstract DateTime LocalToUtc(DateTime local);

        public abstract DateTime UtcToLocal(DateTime utc);

        public abstract List<TimeZoneNamePair> GetAllTimeZones();
    }
    public interface ITimeZoneModel
    {
        string TimeZoneId
        {
            get;
            set;
        }

        string DisplayName
        {
            get;
            set;
        }

        string StandardName
        {
            get;
            set;
        }

        TimeSpan BaseUtcOffset
        {
            get;
            set;
        }

        bool SupportsDayLightSaving
        {
            get;
            set;
        }

        TimeZoneInfo.AdjustmentRule[] AdjustmentRules
        {
            get;
            set;
        }

        TimeSpan GetUtcOffset(DateTime date);

        TimeSpan GetTransitionDelta(DateTime rangeStart, DateTime rangeEnd);

        bool IsTransitionFrame(DateTime start, DateTime end);

        bool IsUsingDayLightSaving(DateTime date);

        TimeZoneInfo.AdjustmentRule GetAdjustmentRuleForDate(DateTime date);
    }
    public class TimeZoneInfoModel : ITimeZoneModel
    {
        private readonly TimeZoneInfo TimeZoneInfo;

        public string TimeZoneId
        {
            get;
            set;
        }

        public string DisplayName
        {
            get;
            set;
        }

        public string StandardName
        {
            get;
            set;
        }

        public TimeSpan BaseUtcOffset
        {
            get;
            set;
        }

        public bool SupportsDayLightSaving
        {
            get;
            set;
        }

        public TimeZoneInfo.AdjustmentRule[] AdjustmentRules
        {
            get;
            set;
        }

        public TimeZoneInfoModel(TimeZoneInfo info)
        {
            this.TimeZoneInfo = info;
            this.AdjustmentRules = info.GetAdjustmentRules();
            this.TimeZoneId = info.Id;
            this.DisplayName = info.DisplayName;
            this.StandardName = info.StandardName;
            this.BaseUtcOffset = info.BaseUtcOffset;
            this.SupportsDayLightSaving = info.SupportsDaylightSavingTime;
        }

        public TimeSpan GetUtcOffset(DateTime date)
        {
            return this.TimeZoneInfo.GetUtcOffset(date);
        }

        public bool IsUsingDayLightSaving(DateTime date)
        {
            return this.TimeZoneInfo.IsDaylightSavingTime(date);
        }

        public bool IsDefaultZone()
        {
            return this.DisplayName.ToLowerInvariant() == "UTC".ToLowerInvariant();
        }

        public TimeSpan GetTransitionDelta(DateTime rangeStart, DateTime rangeEnd)
        {
            return this.GetUtcOffset(rangeStart) - this.GetUtcOffset(rangeEnd);
        }

        public bool IsTransitionFrame(DateTime start, DateTime end)
        {
            return this.IsUsingDayLightSaving(start) != this.IsUsingDayLightSaving(end);
        }

        public bool IsTransitionTimeSlot(DateTime timeSlot)
        {
            return this.IsTransitionFrame(timeSlot.AddHours(-1.0), timeSlot);
        }

        public TimeZoneInfo.AdjustmentRule GetAdjustmentRuleForDate(DateTime date)
        {
            TimeZoneInfo.AdjustmentRule[] adjustmentRules = this.AdjustmentRules;
            for (int i = 0; i < adjustmentRules.Length; i++)
            {
                TimeZoneInfo.AdjustmentRule adjustmentRule = adjustmentRules[i];
                if (adjustmentRule.DateStart < date && adjustmentRule.DateEnd > date)
                {
                    return adjustmentRule;
                }
            }
            return this.AdjustmentRules[0];
        }

        public DateTime GetTransitionStart(TimeZoneInfo.AdjustmentRule rule)
        {
            return this.GetTransitionTime(rule.DaylightTransitionStart);
        }

        public DateTime GetTransitionEnd(TimeZoneInfo.AdjustmentRule rule)
        {
            return this.GetTransitionTime(rule.DaylightTransitionEnd);
        }

        private DateTime GetTransitionTime(TimeZoneInfo.TransitionTime transitionTime)
        {
            int month = transitionTime.Month;
            int num = DateTime.DaysInMonth(DateTime.Now.Year, month);
            int num2 = 1;
            DateTime result = new DateTime(1601, month, 1);
            if (transitionTime.IsFixedDateRule)
            {
                result = result.AddDays((double)(transitionTime.Day - 1));
            }
            else
            {
                while (result.Day < num && (transitionTime.Week != num2 || result.DayOfWeek != transitionTime.DayOfWeek))
                {
                    result = result.AddDays(1.0);
                    int dayofweek = (int)result.DayOfWeek;
                    // if (result.DayOfWeek % (DayOfWeek)7 == DayOfWeek.Sunday)
                    if (dayofweek % 7 == (int)DayOfWeek.Sunday)
                    {
                        num2++;
                    }
                }
            }
            result = result.AddTicks(transitionTime.TimeOfDay.Ticks);
            return result;
        }
    }
    public class TimeZoneProviderCollection : ProviderCollection
    {
        public new TimeZoneProviderBase this[string name]
        {
            get
            {
                return (TimeZoneProviderBase)base[name];
            }
        }

        public override void Add(ProviderBase provider)
        {
            if (provider == null)
            {
                throw new ArgumentNullException("provider");
            }
            if (!(provider is TimeZoneProviderBase))
            {
                throw new ArgumentException("Invalid provider type", "provider");
            }
            base.Add(provider);
        }
    }
    public class TimeZoneInfoProvider : TimeZoneProviderBase, System.IDisposable
    {
        public TimeZoneInfoProvider()
        {
        }

        public TimeZoneInfoProvider(string timeZoneId)
        {
            this.InitOperationZones(timeZoneId);
        }

        public void Initialize(string name, NameValueCollection config)
        {
            base.Initialize(name, config);
            this.InitOperationZones(config["timeZoneId"]);
        }

        private void InitOperationZones(string id)
        {
            if (!string.IsNullOrEmpty(id))
            {
                base.OperationTimeZone = new TimeZoneInfoModel(this.GetTimeZoneInfoById(id));
                return;
            }
            base.OperationTimeZone = new TimeZoneInfoModel(TimeZoneInfo.Utc);
        }

        public static TimeZoneInfoModel GetTimeZoneModelById(string id)
        {
            TimeZoneInfoModel result;
            try
            {
                if (string.IsNullOrEmpty(id))
                {
                    id = TimeZoneInfo.Utc.Id;
                }
                result = new TimeZoneInfoModel(TimeZoneInfo.GetSystemTimeZones().First((TimeZoneInfo timeZoneInfo) => timeZoneInfo.Id == id));
            }
            catch (InvalidOperationException innerException)
            {
                throw new TimeZoneNotFoundException("Time Zone with the provided Id was not found", innerException);
            }
            catch (Exception innerException2)
            {
                throw new TimeZoneNotFoundException("Time Zone with the provided Id was not found", innerException2);
            }
            return result;
        }

        internal static DateTime LocalToUtc(DateTime local, ITimeZoneModel timeZone)
        {
            TimeSpan utcOffset = timeZone.GetUtcOffset(local);
            return new DateTime(local.Add(-utcOffset).Ticks, DateTimeKind.Utc);
        }

        internal static DateTime UtcToLocal(DateTime utc, ITimeZoneModel timeZone)
        {
            TimeSpan utcOffset = timeZone.GetUtcOffset(utc);
            return new DateTime(utc.Add(utcOffset).Ticks, DateTimeKind.Unspecified);
        }

        internal TimeZoneInfo GetTimeZoneInfoById(string id)
        {
            TimeZoneInfo result;
            try
            {
                result = TimeZoneInfo.GetSystemTimeZones().First((TimeZoneInfo timeZoneInfo) => timeZoneInfo.Id == id);
            }
            catch (InvalidOperationException innerException)
            {
                throw new TimeZoneNotFoundException("Time Zone with the provided Id was not found", innerException);
            }
            return result;
        }

        public override DateTime UtcToLocal(DateTime utc)
        {
            return UtcToLocal(utc, base.OperationTimeZone);
        }

        public override DateTime LocalToUtc(DateTime local)
        {
            return LocalToUtc(local, base.OperationTimeZone);
        }

        public override List<TimeZoneNamePair> GetAllTimeZones()
        {
            return (from timeZoneInfo in TimeZoneInfo.GetSystemTimeZones()
                    select new TimeZoneNamePair
                    {
                        Id = timeZoneInfo.Id,
                        DisplayName = timeZoneInfo.DisplayName
                    }).ToList<TimeZoneNamePair>();
        }

        public void Dispose()
        {
            this.Dispose(true);
            GC.SuppressFinalize(this);
        }

        protected virtual void Dispose(bool disposing)
        {
            if (disposing)
            {
                base.OperationTimeZone = null;
            }
        }
    }
    #endregion

    [Flags]
    public enum RecurrenceDay
    {
        None = 0,
        Sunday = 1,
        Monday = 2,
        Tuesday = 4,
        Wednesday = 8,
        Thursday = 16,
        Friday = 32,
        Saturday = 64,
        EveryDay = 127,
        WeekDays = 62,
        WeekendDays = 65
    }
    public enum RecurrenceFrequency
    {
        None,
        Hourly,
        Daily,
        Weekly,
        Monthly,
        Yearly
    }
    public enum RecurrenceMonth
    {
        None,
        January,
        February,
        March,
        April,
        May,
        June,
        July,
        August,
        September,
        October,
        November,
        December
    }

    [System.Serializable]
    public class HourlyRecurrenceRule : RecurrenceRule
    {
        public int Interval
        {
            get
            {
                return this.rulePattern.Interval;
            }
        }

        private HourlyRecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
            : base(info, context)
        {
        }

        public HourlyRecurrenceRule(int interval, RecurrenceRange range)
        {
            this.rulePattern.Frequency = RecurrenceFrequency.Hourly;
            this.rulePattern.Interval = interval;
            this.rulePattern.DaysOfWeekMask = RecurrenceDay.None;
            this.rulePattern.DayOfMonth = 0;
            this.rulePattern.DayOrdinal = 0;
            this.rulePattern.Month = RecurrenceMonth.None;
            this.ruleRange = range;
        }

        protected override DateTime GetOccurrenceStart(int index)
        {
            return this.ruleRange.Start.Add(new TimeSpan(index * this.rulePattern.Interval, 0, 0));
        }

        protected override bool MatchAdvancedPattern(DateTime start)
        {
            return true;
        }
    }
    public class RecurrencePattern : IEquatable<RecurrencePattern>
    {
        private RecurrenceFrequency _frequency;

        private int _interval;

        private RecurrenceDay _daysOfWeekMask;

        private int _dayOfMonth;

        private int _dayOrdinal;

        private RecurrenceMonth _month;

        private DayOfWeek _firstDayOfWeek;

        public RecurrenceFrequency Frequency
        {
            get
            {
                return this._frequency;
            }
            set
            {
                this._frequency = value;
            }
        }

        public int Interval
        {
            get
            {
                return this._interval;
            }
            set
            {
                this._interval = value;
            }
        }

        public RecurrenceDay DaysOfWeekMask
        {
            get
            {
                return this._daysOfWeekMask;
            }
            set
            {
                this._daysOfWeekMask = value;
            }
        }

        public int DayOfMonth
        {
            get
            {
                return this._dayOfMonth;
            }
            set
            {
                this._dayOfMonth = value;
            }
        }

        public int DayOrdinal
        {
            get
            {
                return this._dayOrdinal;
            }
            set
            {
                this._dayOrdinal = value;
            }
        }

        public RecurrenceMonth Month
        {
            get
            {
                return this._month;
            }
            set
            {
                this._month = value;
            }
        }

        public DayOfWeek FirstDayOfWeek
        {
            get
            {
                return this._firstDayOfWeek;
            }
            set
            {
                this._firstDayOfWeek = value;
            }
        }

        public override bool Equals(object obj)
        {
            RecurrencePattern other = obj as RecurrencePattern;
            return obj != null && this.Equals(other);
        }

        public override int GetHashCode()
        {
            return this.Frequency.GetHashCode() ^ this.Interval.GetHashCode() ^ this.DaysOfWeekMask.GetHashCode() ^ this.DayOfMonth.GetHashCode() ^ this.DayOrdinal.GetHashCode() ^ this.Month.GetHashCode();
        }

        public bool Equals(RecurrencePattern other)
        {
            return !(other == null) && (this.Frequency == other.Frequency && this.Interval == other.Interval && this.DaysOfWeekMask == other.DaysOfWeekMask && this.DayOfMonth == other.DayOfMonth && this.DayOrdinal == other.DayOrdinal) && this.Month == other.Month;
        }
        
    }
    public class RecurrenceRange : System.IEquatable<RecurrenceRange>
    {
        private DateTime _start = DateTime.MinValue;

        private TimeSpan _eventDuration = TimeSpan.Zero;

        private DateTime _recursUntil = DateTime.MaxValue;

        private int _maxOccurrences = 2147483647;

        public DateTime Start
        {
            get
            {
                return this._start;
            }
            set
            {
                this._start = DateHelper.AssumeUtc(value);
            }
        }

        public TimeSpan EventDuration
        {
            get
            {
                return this._eventDuration;
            }
            set
            {
                this._eventDuration = value;
            }
        }

        public DateTime RecursUntil
        {
            get
            {
                return this._recursUntil;
            }
            set
            {
                this._recursUntil = ((value < DateTime.MaxValue) ? DateHelper.AssumeUtc(value) : DateTime.MaxValue);
            }
        }

        public int MaxOccurrences
        {
            get
            {
                return this._maxOccurrences;
            }
            set
            {
                this._maxOccurrences = value;
            }
        }

        public RecurrenceRange()
        {
        }

        public RecurrenceRange(DateTime start, TimeSpan duration, DateTime recursUntil, int maxOccurrences)
        {
            this._start = start;
            this._eventDuration = duration;
            this._recursUntil = recursUntil;
            this._maxOccurrences = maxOccurrences;
        }

        public override bool Equals(object obj)
        {
            RecurrenceRange other = obj as RecurrenceRange;
            return obj != null && this.Equals(other);
        }
        public override int GetHashCode()
        {
            return this._start.GetHashCode() ^ this._eventDuration.GetHashCode() ^ this._recursUntil.GetHashCode() ^ this._maxOccurrences.GetHashCode();
        }
        public bool Equals(RecurrenceRange other)
        {
            return !(other == null) && (RecurrenceRange.DatesAreEqualIgnoringMillis(this._start, other.Start) && this._eventDuration == other.EventDuration && RecurrenceRange.DatesAreEqualIgnoringMillis(this._recursUntil, other.RecursUntil)) && this._maxOccurrences == other.MaxOccurrences;
        }
        private static bool DatesAreEqualIgnoringMillis(DateTime first, DateTime second)
        {
            return first.Year == second.Year && first.Month == second.Month && first.Hour == second.Hour && first.Minute == second.Minute && first.Second == second.Second;
        }
    }
    public enum RecurrenceRangeType
    {
        Indefinitely,
        GivenOccurrences,
        UntilGivenDate
    }

    [TypeConverter(typeof(RecurrenceRuleConverter))]
    [Serializable]
    public abstract class RecurrenceRule : System.Runtime.Serialization.ISerializable, IEquatable<RecurrenceRule>
    {
        private class EmptyRecurrenceRule : RecurrenceRule
        {
        }

        private DateTime _effectiveStart = DateTime.MinValue;

        private DateTime _effectiveEnd = DateTime.MaxValue;

        private IList<DateTime> _exceptions = new List<DateTime>();

        private int _maximumCandidates = 3000;

        protected RecurrencePattern rulePattern = new RecurrencePattern();

        protected RecurrenceRange ruleRange = new RecurrenceRange();

        public static readonly RecurrenceRule Empty = new RecurrenceRule.EmptyRecurrenceRule();

        public RecurrenceRange Range
        {
            get
            {
                return this.ruleRange;
            }
        }

        public RecurrencePattern Pattern
        {
            get
            {
                return this.rulePattern;
            }
        }

        public virtual IEnumerable<DateTime> Occurrences
        {
            get
            {
                int num = 0;
                int i = 0;
                while (i < this.ruleRange.MaxOccurrences)
                {
                    int index;
                    num = (index = num) + 1;
                    DateTime occurrenceStart = this.GetOccurrenceStart(index);
                    if (this.ruleRange.RecursUntil <= occurrenceStart || this._effectiveEnd < occurrenceStart || this.MaximumCandidates < num)
                    {
                        break;
                    }
                    if (this.MatchAdvancedPattern(occurrenceStart))
                    {
                        i++;
                        if (!(occurrenceStart < this._effectiveStart) && !this._exceptions.Contains(occurrenceStart))
                        {
                            yield return occurrenceStart;
                        }
                    }
                }
                yield break;
            }
        }

        public bool HasOccurrences
        {
            get
            {
                return this.Occurrences.GetEnumerator().MoveNext();
            }
        }

        public virtual IList<DateTime> Exceptions
        {
            get
            {
                return this._exceptions;
            }
            set
            {
                this._exceptions = value;
            }
        }

        public bool HasExceptions
        {
            get
            {
                return 0 < this._exceptions.Count;
            }
        }

        public int MaximumCandidates
        {
            get
            {
                return this._maximumCandidates;
            }
            set
            {
                this._maximumCandidates = value;
            }
        }

        protected DateTime EffectiveStart
        {
            get
            {
                if (this._effectiveStart < this.ruleRange.Start)
                {
                    return this.ruleRange.Start;
                }
                return this._effectiveStart;
            }
        }

        protected RecurrenceRule(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
        {
            RecurrenceRule recurrenceRule;
            if (!RecurrenceRule.TryParse(info.GetString("RRULE"), out recurrenceRule))
            {
                throw new InvalidOperationException("Deserialization failed. Parsing not successfull.");
            }
            this.rulePattern = recurrenceRule.Pattern;
            this.ruleRange = recurrenceRule.Range;
            this._exceptions = recurrenceRule.Exceptions;
        }

        protected RecurrenceRule()
        {
        }

        public static RecurrenceRule FromPatternAndRange(RecurrencePattern pattern, RecurrenceRange range)
        {
            if (pattern == null || range == null)
            {
                return null;
            }
            switch (pattern.Frequency)
            {
                case RecurrenceFrequency.Hourly:
                    return new HourlyRecurrenceRule(pattern.Interval, range);
                case RecurrenceFrequency.Daily:
                    if (0 < pattern.Interval)
                    {
                        return new DailyRecurrenceRule(pattern.Interval, range);
                    }
                    if (pattern.DaysOfWeekMask != RecurrenceDay.EveryDay)
                    {
                        return new DailyRecurrenceRule(pattern.DaysOfWeekMask, range);
                    }
                    break;
                case RecurrenceFrequency.Weekly:
                    if (0 < pattern.Interval && pattern.DaysOfWeekMask != RecurrenceDay.None)
                    {
                        return new WeeklyRecurrenceRule(pattern.Interval, pattern.DaysOfWeekMask, range, pattern.FirstDayOfWeek);
                    }
                    break;
                case RecurrenceFrequency.Monthly:
                    if (0 < pattern.DayOfMonth && 0 < pattern.Interval)
                    {
                        return new MonthlyRecurrenceRule(pattern.DayOfMonth, pattern.Interval, range);
                    }
                    if (pattern.DayOrdinal != 0 && pattern.DaysOfWeekMask != RecurrenceDay.None && 0 < pattern.Interval)
                    {
                        return new MonthlyRecurrenceRule(pattern.DayOrdinal, pattern.DaysOfWeekMask, pattern.Interval, range);
                    }
                    break;
                case RecurrenceFrequency.Yearly:
                    if (pattern.Month != RecurrenceMonth.None && 0 < pattern.DayOfMonth)
                    {
                        return new YearlyRecurrenceRule(pattern.Month, pattern.DayOfMonth, range, pattern.Interval);
                    }
                    if (pattern.DayOrdinal != 0 && pattern.Month != RecurrenceMonth.None && pattern.DaysOfWeekMask != RecurrenceDay.None)
                    {
                        return new YearlyRecurrenceRule(pattern.DayOrdinal, pattern.Month, pattern.DaysOfWeekMask, range, pattern.Interval);
                    }
                    if (pattern.Month != RecurrenceMonth.None)
                    {
                        return new YearlyRecurrenceRule(pattern.Month, range.Start.Day, range, pattern.Interval);
                    }
                    break;
            }
            return null;
        }

        public static bool TryParse(string input, out RecurrenceRule rrule)
        {
            if (string.IsNullOrEmpty(input))
            {
                rrule = null;
                return false;
            }
            RecurrenceRange recurrenceRange = new RecurrenceRange();
            RecurrencePattern recurrencePattern = new RecurrencePattern();
            List<DateTime> list = new List<DateTime>();
            DateTime? dateTime = null;
            DateTime? dateTime2 = null;
            bool result = false;
            try
            {
                input = input.Trim();
                string[] array = input.Split(new char[]
                {
                    '\n'
                });
                for (int i = 0; i < array.Length; i++)
                {
                    string text = array[i];
                    string text2 = text.Trim();
                    Match match = Regex.Match(text2, "^(DTSTART|DTEND):(.*)$", RegexOptions.IgnoreCase);
                    DateTime value;
                    if (match.Success && RecurrenceRule.TryParseDateTime(match.Groups[2].Value, out value))
                    {
                        if (match.Groups[1].Value == "DTSTART")
                        {
                            dateTime = new DateTime?(value);
                        }
                        else
                        {
                            dateTime2 = new DateTime?(value);
                        }
                    }
                    ParseRRule(text2, recurrenceRange, recurrencePattern);
                    ParseExceptions(text2, list);
                }
                if (dateTime.HasValue && dateTime2.HasValue)
                {
                    recurrenceRange.Start = dateTime.Value;
                    recurrenceRange.EventDuration = dateTime2.Value.Subtract(dateTime.Value);
                    rrule = FromPatternAndRange(recurrencePattern, recurrenceRange);
                    rrule.Exceptions = list;
                    result = (rrule != null);
                }
                else
                {
                    rrule = null;
                }
            }
            catch (Exception)
            {
                result = false;
                rrule = null;
            }
            return result;
        }
        //Custom TryParse
        public static bool TryParseWithEventDates(string input, out List<RecurringEventDates> datelist)
        {
            RecurrenceRule rrule = null;
            if (string.IsNullOrEmpty(input))
            {
                datelist = null;
                return false;
            }
            RecurrenceRange recurrenceRange = new RecurrenceRange();
            RecurrencePattern recurrencePattern = new RecurrencePattern();
            List<DateTime> list = new List<DateTime>();
            DateTime? dateTime = null;
            DateTime? dateTime2 = null;
            bool result = false;
           
            try
            {
                input = input.Trim();
                string[] array = input.Split(new char[]
                {
                    '\n'
                });
                for (int i = 0; i < array.Length; i++)
                {
                    string text = array[i];
                    string text2 = text.Trim();
                    Match match = Regex.Match(text2, "^(DTSTART|DTEND):(.*)$", RegexOptions.IgnoreCase);
                    DateTime value;
                    if (match.Success && TryParseDateTime(match.Groups[2].Value, out value))
                    {
                        if (match.Groups[1].Value == "DTSTART")
                        {
                            dateTime = new DateTime?(value);
                        }
                        else
                        {
                            dateTime2 = new DateTime?(value);
                        }
                    }
                    ParseRRule(text2, recurrenceRange, recurrencePattern);
                    ParseExceptions(text2, list);
                }
                if (dateTime.HasValue && dateTime2.HasValue)
                {
                    recurrenceRange.Start = dateTime.Value;
                    recurrenceRange.EventDuration = dateTime2.Value.Subtract(dateTime.Value);
                    rrule = FromPatternAndRange(recurrencePattern, recurrenceRange);
                    rrule.Exceptions = list;
                    datelist = new List<RecurringEventDates>();
                    foreach (var item in rrule.Occurrences)
                    {
                        datelist.Add(new RecurringEventDates { StartDate = item, EndDate = item.Add(recurrenceRange.EventDuration) });
                    }

                    result = (datelist != null);
                }
                else
                {
                    datelist = null;
                    rrule = null;
                }
            }
            catch (Exception)
            {
                result = false;
                datelist = null;
                rrule = null;
            }
            return result;
        }

        public static RecurrenceRule TryParse(string input)
        {
            RecurrenceRule result = null;
            RecurrenceRule.TryParse(input, out result);
            return result;
        }

        public static bool TryParse(string input, string timeZoneID, out RecurrenceRule rrule)
        {
            if (RecurrenceRule.TryParse(input, out rrule))
            {
                RecurrenceRule.ConvertRecurrenceRuleToTimeZone(timeZoneID, rrule);
            }
            return rrule != null;
        }

        private static void ConvertRecurrenceRuleToTimeZone(string timeZoneID, RecurrenceRule rrule)
        {
            rrule.Range.Start = TimeZoneInfoProvider.UtcToLocal(rrule.Range.Start, TimeZoneInfoProvider.GetTimeZoneModelById(timeZoneID));
            if (rrule.Range.RecursUntil < DateTime.MaxValue)
            {
                rrule.Range.RecursUntil = TimeZoneInfoProvider.UtcToLocal(rrule.Range.RecursUntil, TimeZoneInfoProvider.GetTimeZoneModelById(timeZoneID));
            }
            for (int i = 0; i < rrule.Exceptions.Count; i++)
            {
                rrule.Exceptions[i] = TimeZoneInfoProvider.UtcToLocal(rrule.Exceptions[i], TimeZoneInfoProvider.GetTimeZoneModelById(timeZoneID));
            }
        }

        private static void ParseRRule(string line, RecurrenceRange parsedRange, RecurrencePattern parsedPattern)
        {
            Match match = Regex.Match(line, "^(RRULE:)(.*)$", RegexOptions.IgnoreCase);
            if (match.Success)
            {
                string value = match.Groups[2].Value;
                Match match2 = Regex.Match(value, "FREQ=(HOURLY|DAILY|WEEKLY|MONTHLY|YEARLY)", RegexOptions.IgnoreCase);
                if (match2.Success)
                {
                    parsedPattern.Frequency = (RecurrenceFrequency)Enum.Parse(typeof(RecurrenceFrequency), match2.Groups[1].Value, true);
                }
                Match match3 = Regex.Match(value, "COUNT=(\\d{1,4})", RegexOptions.IgnoreCase);
                if (match3.Success)
                {
                    parsedRange.MaxOccurrences = int.Parse(match3.Groups[1].Value);
                }
                Match match4 = Regex.Match(value, "UNTIL=([\\w\\d]*)", RegexOptions.IgnoreCase);
                DateTime recursUntil;
                if (match4.Success && TryParseDateTime(match4.Groups[1].Value, out recursUntil))
                {
                    parsedRange.RecursUntil = recursUntil;
                }
                Match match5 = Regex.Match(value, "INTERVAL=(\\d{1,})", RegexOptions.IgnoreCase);
                if (match5.Success)
                {
                    parsedPattern.Interval = int.Parse(match5.Groups[1].Value);
                }
                else
                {
                    parsedPattern.Interval = 1;
                }
                Match match6 = Regex.Match(value, "BYSETPOS=(-?\\d{1})", RegexOptions.IgnoreCase);
                if (match6.Success)
                {
                    parsedPattern.DayOrdinal = int.Parse(match6.Groups[1].Value);
                }
                Match match7 = Regex.Match(value, "BYMONTHDAY=(\\d{1,2})", RegexOptions.IgnoreCase);
                if (match7.Success)
                {
                    parsedPattern.DayOfMonth = int.Parse(match7.Groups[1].Value);
                }
                Match match8 = Regex.Match(value, "BYDAY=(-?\\d{1})?([\\w,]*)", RegexOptions.IgnoreCase);
                if (match8.Success)
                {
                    if (!string.IsNullOrEmpty(match8.Groups[1].Value))
                    {
                        parsedPattern.DayOrdinal = int.Parse(match8.Groups[1].Value);
                    }
                    RecurrenceDay daysOfWeekMask;
                    if (TryParseDayOfWeekMask(match8.Groups[2].Value, out daysOfWeekMask))
                    {
                        parsedPattern.DaysOfWeekMask = daysOfWeekMask;
                    }
                }
                Match match9 = Regex.Match(value, "BYMONTH=(\\d{1,2})", RegexOptions.IgnoreCase);
                if (match9.Success)
                {
                    parsedPattern.Month = (RecurrenceMonth)Enum.Parse(typeof(RecurrenceMonth), match9.Groups[1].Value, true);
                }
                Match match10 = Regex.Match(value, "WKST=([\\w,]*)", RegexOptions.IgnoreCase);
                if (match10.Success)
                {
                    parsedPattern.FirstDayOfWeek = ParseDayOfWeek(match10.Groups[1].Value);
                }
            }
        }

        private static void ParseExceptions(string line, ICollection<DateTime> parsedExceptions)
        {
            Match match = Regex.Match(line, "^(EXDATE):(.*)$", RegexOptions.IgnoreCase);
            if (match.Success)
            {
                string[] array = match.Groups[2].Value.Split(new char[]
                {
                    ','
                });
                for (int i = 0; i < array.Length; i++)
                {
                    string input = array[i];
                    DateTime item;
                    if (TryParseDateTime(input, out item))
                    {
                        parsedExceptions.Add(item);
                    }
                }
            }
        }

        protected static bool IsValidValue<T>(T value, T minValue, T maxValue) where T : IComparable
        {
            return value.CompareTo(minValue) >= 0 || value.CompareTo(maxValue) <= 0;
        }

        protected static void ValidateValue<T>(string name, T value, T minValue, T maxValue) where T : IComparable
        {
            if (value.CompareTo(minValue) <= 0 || value.CompareTo(maxValue) >= 0)
            {
                throw new ArgumentOutOfRangeException(string.Format("{0} is out of range. Actual value is {1}, allowed range is [{2} - {3}]", new object[]
                {
                    name,
                    value,
                    minValue,
                    maxValue
                }));
            }
        }

        private static bool TryParseDateTime(string input, out DateTime date)
        {
            Match match = Regex.Match(input, "^(\\d{4})(\\d{2})(\\d{2})T(\\d{2})(\\d{2})(\\d{2})(Z)(.*)$", RegexOptions.IgnoreCase);
            if (match.Success)
            {
                int num = int.Parse(match.Groups[1].Value);
                int num2 = int.Parse(match.Groups[2].Value);
                int num3 = int.Parse(match.Groups[3].Value);
                int num4 = int.Parse(match.Groups[4].Value);
                int num5 = int.Parse(match.Groups[5].Value);
                int num6 = int.Parse(match.Groups[6].Value);
                bool flag = true;
                flag &= IsValidValue(num, 1900, 2900);
                flag &= IsValidValue(num2, 1, 12);
                flag &= IsValidValue(num3, 1, 31);
                flag &= IsValidValue(num4, 0, 23);
                flag &= IsValidValue(num5, 0, 59);
                flag &= IsValidValue(num6, 0, 59);
                if (flag)
                {
                    date = new DateTime(num, num2, num3, num4, num5, num6, 0, DateTimeKind.Utc);
                    return true;
                }
            }
            date = DateTime.MinValue;
            return false;
        }

        private static bool TryParseDayOfWeekMask(string input, out RecurrenceDay mask)
        {
            var dictionary = new Dictionary<string, RecurrenceDay>
            {
                { "MO", RecurrenceDay.Monday },
                { "TU", RecurrenceDay.Tuesday },
                { "WE", RecurrenceDay.Wednesday },
                { "TH", RecurrenceDay.Thursday },
                { "FR", RecurrenceDay.Friday },
                { "SA", RecurrenceDay.Saturday },
                { "SU", RecurrenceDay.Sunday }
            };
            mask = RecurrenceDay.None;
            string[] array = input.Split(new char[]
            {
                ','
            });
            for (int i = 0; i < array.Length; i++)
            {
                string key = array[i];
                if (!dictionary.ContainsKey(key))
                {
                    return false;
                }
                mask |= dictionary[key];
            }
            return true;
        }

        private static DayOfWeek ParseDayOfWeek(string input)
        {
            Dictionary<string, DayOfWeek> dictionary = new Dictionary<string, DayOfWeek>
            {
                { "MO", DayOfWeek.Monday },
                { "TU", DayOfWeek.Tuesday },
                { "WE", DayOfWeek.Wednesday },
                { "TH", DayOfWeek.Thursday },
                { "FR", DayOfWeek.Friday },
                { "SA", DayOfWeek.Saturday },
                { "SU", DayOfWeek.Sunday }
            };
            if (dictionary.ContainsKey(input))
            {
                return dictionary[input];
            }
            return DayOfWeek.Sunday;
        }

        public void SetEffectiveRange(DateTime start, DateTime end)
        {
            if (end < start)
            {
                throw new ArgumentException("The end date is before the start date.");
            }
            this._effectiveStart = DateHelper.AssumeUtc(start);
            this._effectiveEnd = DateHelper.AssumeUtc(end);
        }

        public void ClearEffectiveRange()
        {
            this._effectiveStart = DateTime.MinValue;
            this._effectiveEnd = DateTime.MaxValue;
        }

        public override string ToString()
        {
            System.Text.StringBuilder stringBuilder = new System.Text.StringBuilder();
            DateTime date = this.ruleRange.Start.Add(this.ruleRange.EventDuration);
            stringBuilder.AppendFormat("DTSTART:{0}\r\n", RecurrenceRule.FormatDateTime(this.ruleRange.Start, true, true));
            stringBuilder.AppendFormat("DTEND:{0}\r\n", RecurrenceRule.FormatDateTime(date, true, true));
            stringBuilder.AppendFormat("RRULE:{0}\r\n", this.FormatRRule());
            stringBuilder.Append(this.FormatExceptions());
            return stringBuilder.ToString();
        }
        public string ToString(TimeZoneInfoProvider provider)
        {
            System.Text.StringBuilder stringBuilder = new System.Text.StringBuilder();
            DateTime utc = this.ruleRange.Start.Add(this.ruleRange.EventDuration);
            stringBuilder.Append("DTSTART;");
            stringBuilder.AppendFormat("TZID=\"{0}\":{1}", provider.OperationTimeZone.TimeZoneId, RecurrenceRule.FormatDateTime(provider.UtcToLocal(this.ruleRange.Start), true, false));
            stringBuilder.Append("\r\n");
            stringBuilder.Append("DTEND;");
            stringBuilder.AppendFormat("TZID=\"{0}\":{1}", provider.OperationTimeZone.TimeZoneId, RecurrenceRule.FormatDateTime(provider.UtcToLocal(utc), true, false));
            stringBuilder.Append("\r\n");
            stringBuilder.AppendFormat("RRULE:{0}\r\n", this.FormatRRule());
            stringBuilder.Append(this.FormatExceptions());
            return stringBuilder.ToString();
        }

        public override int GetHashCode()
        {
            return this.Pattern.GetHashCode() ^ this.Range.GetHashCode();
        }

        public override bool Equals(object obj)
        {
            RecurrenceRule other = obj as RecurrenceRule;
            return obj != null && this.Equals(other);
        }

        public bool Equals(RecurrenceRule other)
        {
            return !(other == null) && this.Pattern == other.Pattern && this.Range == other.Range;
        }

       

        protected virtual DateTime GetOccurrenceStart(int index)
        {
            throw new InvalidOperationException("Must override GetOccurrenceStart(int index).");
        }

        protected virtual bool MatchAdvancedPattern(DateTime start)
        {
            throw new InvalidOperationException("Must override MatchAdvancedPattern(DateTime start).");
        }

        protected bool MatchDayOfWeekMask(DateTime start)
        {
            RecurrenceDay recurrenceDay = (RecurrenceDay)Enum.Parse(typeof(RecurrenceDay), start.DayOfWeek.ToString());
            return (recurrenceDay & this.rulePattern.DaysOfWeekMask) == recurrenceDay;
        }

        protected bool MatchDayOrdinal(DateTime date)
        {
            if (this.rulePattern.DayOrdinal == 0)
            {
                return true;
            }
            if (0 >= this.rulePattern.DayOrdinal)
            {
                return this.MatchDayOrdinalNegative(date);
            }
            return this.MatchDayOrdinalPositive(date);
        }

        private static string FormatDateTime(DateTime date, bool containsTime, bool utc = true)
        {
            System.Text.StringBuilder stringBuilder = new System.Text.StringBuilder();
            DateTime dateTime = date.ToUniversalTime();
            stringBuilder.AppendFormat("{0:00}{1:00}{2:00}", dateTime.Year, dateTime.Month, dateTime.Day);
            if (containsTime)
            {
                stringBuilder.AppendFormat("T{0:00}{1:00}{2:00}", dateTime.Hour, dateTime.Minute, dateTime.Second);
            }
            if (utc)
            {
                stringBuilder.Append("Z");
            }
            return stringBuilder.ToString();
        }

        private string FormatRRule()
        {
            System.Text.StringBuilder stringBuilder = new System.Text.StringBuilder();
            stringBuilder.AppendFormat("FREQ={0};", this.rulePattern.Frequency.ToString().ToUpperInvariant());
            if (0 < this.ruleRange.MaxOccurrences && this.ruleRange.MaxOccurrences < 2147483647)
            {
                stringBuilder.AppendFormat("COUNT={0};", this.ruleRange.MaxOccurrences);
            }
            else if (DateTime.MinValue < this.ruleRange.RecursUntil && this.ruleRange.RecursUntil < DateTime.MaxValue)
            {
                stringBuilder.AppendFormat("UNTIL={0};", FormatDateTime(this.ruleRange.RecursUntil, true, true));
            }
            if (0 < this.rulePattern.Interval)
            {
                stringBuilder.AppendFormat("INTERVAL={0};", this.rulePattern.Interval);
            }
            if (this.rulePattern.DayOrdinal != 0)
            {
                stringBuilder.AppendFormat("BYSETPOS={0};", this.rulePattern.DayOrdinal);
            }
            if (0 < this.rulePattern.DayOfMonth)
            {
                stringBuilder.AppendFormat("BYMONTHDAY={0};", this.rulePattern.DayOfMonth);
            }
            if (this.rulePattern.DaysOfWeekMask != RecurrenceDay.None)
            {
                Dictionary<RecurrenceDay, string> dictionary = new Dictionary<RecurrenceDay, string>
                {
                    { RecurrenceDay.Monday, "MO" },
                    { RecurrenceDay.Tuesday, "TU" },
                    { RecurrenceDay.Wednesday, "WE" },
                    { RecurrenceDay.Thursday, "TH" },
                    { RecurrenceDay.Friday, "FR" },
                    { RecurrenceDay.Saturday, "SA" },
                    { RecurrenceDay.Sunday, "SU" }
                };
                List<string> list = new List<string>();
                foreach (RecurrenceDay current in dictionary.Keys)
                {
                    if ((this.rulePattern.DaysOfWeekMask & current) == current)
                    {
                        list.Add(dictionary[current]);
                    }
                }
                stringBuilder.AppendFormat("BYDAY={0};", string.Join(",", list.ToArray()));
            }
            if (this.rulePattern.Month != RecurrenceMonth.None)
            {
                stringBuilder.AppendFormat("BYMONTH={0};", (int)this.rulePattern.Month);
            }
            if (this.rulePattern.FirstDayOfWeek != DayOfWeek.Sunday)
            {
                string arg = this.rulePattern.FirstDayOfWeek.ToString().ToUpperInvariant().Substring(0, 2);
                stringBuilder.AppendFormat("WKST={0};", arg);
            }
            string text = stringBuilder.ToString();
            if (text[text.Length - 1] == ';')
            {
                text = text.Substring(0, text.Length - 1);
            }
            return text;
        }

        private string FormatExceptions()
        {
            if (this._exceptions.Count == 0)
            {
                return string.Empty;
            }
            string[] array = new string[this._exceptions.Count];
            for (int i = 0; i < this._exceptions.Count; i++)
            {
                array[i] = FormatDateTime(this._exceptions[i], true, true);
            }
            return string.Format("EXDATE:{0}\r\n", string.Join(",", array));
        }

        private bool MatchDayOrdinalPositive(DateTime date)
        {
            DateTime dateTime = DateHelper.GetFirstDayOfMonth(date);
            int num = 0;
            while (dateTime <= date)
            {
                if (this.MatchDayOfWeekMask(dateTime))
                {
                    num++;
                }
                dateTime = dateTime.AddDays(1.0);
            }
            return num == this.rulePattern.DayOrdinal;
        }

        private bool MatchDayOrdinalNegative(DateTime date)
        {
            DateTime dateTime = DateHelper.GetLastDayOfMonth(date).AddHours(23.0).AddMinutes(59.0).AddSeconds(59.0);
            int num = 0;
            while (date < dateTime)
            {
                if (this.MatchDayOfWeekMask(dateTime))
                {
                    num--;
                }
                dateTime = dateTime.AddDays(-1.0);
            }
            return num == this.rulePattern.DayOrdinal;
        }

        public virtual void GetObjectData(System.Runtime.Serialization.SerializationInfo info, System.Runtime.Serialization.StreamingContext context)
        {
            info.AddValue("RRULE", this.ToString());
        }
    }
    
    public class RecurrenceRuleConverter : TypeConverter
    {
        public override bool CanConvertFrom(ITypeDescriptorContext context, Type sourceType)
        {
            return sourceType == typeof(string) || base.CanConvertFrom(context, sourceType);
        }

        public override object ConvertFrom(ITypeDescriptorContext context, System.Globalization.CultureInfo culture, object value)
        {
            if (value == null)
            {
                throw new InvalidOperationException("Cannot convert from null value.");
            }
            string text = value as string;
            if (!string.IsNullOrEmpty(text))
            {
                RecurrenceRule result;
                RecurrenceRule.TryParse(text, out result);
                return result;
            }
            return base.ConvertFrom(context, culture, value);
        }

        public override bool CanConvertTo(ITypeDescriptorContext context, Type destinationType)
        {
            return destinationType == typeof(string) || base.CanConvertTo(context, destinationType);
        }

        public override object ConvertTo(ITypeDescriptorContext context, System.Globalization.CultureInfo culture, object value, Type destinationType)
        {
            if (destinationType == typeof(string))
            {
                RecurrenceRule recurrenceRule = value as RecurrenceRule;
                if (recurrenceRule != null)
                {
                    return recurrenceRule.ToString();
                }
            }
            return base.ConvertTo(context, culture, value, destinationType);
        }

        public override bool IsValid(ITypeDescriptorContext context, object value)
        {
            string text = value as string;
            if (!string.IsNullOrEmpty(text))
            {
                RecurrenceRule o;
                RecurrenceRule.TryParse(text, out o);
                return o != null;
            }
            return base.IsValid(context, value);
        }
    }
    public enum RecurrenceState
    {
        NotRecurring,
        Master,
        Occurrence,
        Exception
    }

}