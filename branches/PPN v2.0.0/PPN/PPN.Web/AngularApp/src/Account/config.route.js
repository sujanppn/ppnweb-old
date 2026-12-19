


(function (app) {
    'use strict';

    app.config(['$routeProvider', function ($routeProvider) {
        var v = '?v=' + 1.156;
        $routeProvider.
            when('/login', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/login.html' + v,
                controller: 'LoginCtrl',
                resolve: loginCheck()
            }).
            when('/register', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/register.html' + v,
               // controller: 'LoginCtrl',
                resolve: loginCheck()
            }).
            when('/loginorg', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/Organizationlogin.html' + v,
                controller: 'LoginV2Ctrl',
                resolve: loginCheck()
            }).
            when('/registerV2', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/registerV2.html' + v,
                controller: 'LoginV2Ctrl',
                resolve: loginCheck()
            }).
            when('/parentregister', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/parentRegister.html' + v,
                controller: 'ParentRegisterCtrl',
                resolve: loginCheck()
            }).
            when('/joingroup', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/joingroup.html' + v,
                controller: 'JoinGroupCtrl',
                // resolve: loginCheck()
            }).
            when('/forgotpassword', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/forgotpassword.html' + v,
                controller: 'ForgotPwdCtrl',
                resolve: loginCheck()
            }).
            when('/resendverificationLink', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/resendverificationLink.html' + v,
                controller: 'ResendVerificationLinkCtrl',
                resolve: loginCheck()
            }).
            when('/parentrequestlandpage', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/ParentRequestLanding.html' + v,
                controller: 'ParentRequestLandCtrl',
                resolve: loginCheck()
            }).
            when('/unverifiedplayer', {
                templateUrl: baseURL + '/AngularApp/src/Account/views/UnverifiedPlayerRegister.html' + v,
                controller: 'UnverifiedPlayerRegisterCtrl'
            }).


            otherwise({
                redirectTo: '/login'
            });
    }]);



    var loginCheck = function () {
        return {
            load: ['$q', '$location', '$timeout', function ($q, $location, $timeout) {
                var deferred = $q.defer();
                $timeout(function () {
                    if (localStorage['_Token'] !== undefined && localStorage['_Token'] !== null && typeof localStorage['_Token'] !== 'undefined') {
                        deferred.reject();
                        window.location = window.baseURL;
                    } else {
                        deferred.resolve();
                    }
                    return deferred.promise;
                }, 100);

            }]
        };
    };

    app.directive('customdatepicker', ['$window', '$templateCache', function ($window, $templateCache) {

        if (!$window.moment) {
            console.log('moment.js is required for this datepicker, http://momentjs.com/');
            return {
                link: function () { }
            };
        }

        var fileName = 'datepicker.directive.html';
        var template = $templateCache.get(fileName);

        if (!template) {
            template = [
                '<form name="datepicker">',
                '<div class="btn-group btn-group-justified  date-btn-wrapper" role="group">',
                '<div ng-repeat="i in localeOrder track by $index" class="btn-group date-btn-group " role="group">',
                '<button type="button" class="btn btn-default dropdown-toggle" data-toggle="dropdown" style="width: 100%;">',
                '<span ng-bind="date[options[i].name] || options[i].initLabel"> </span>',
                '<span class="caret"></span>',
                '</button>',

                '<ul class="dropdown-menu" role="menu">',
                '<li ng-repeat="(j, option) in options[i].options track by $index" ng-class="{\'selectedval\': option.selected === true, \'disabled\': option.disabled === true}">',
                '<a ng-click="select(options[i].name, option)" ng-bind="options[i].labels[j] || option.value"></a>',
                '</li>',
                '</ul>',

                '</div>',
                '</div>',
                '</form>'

            ].join('');
            $templateCache.put(fileName, template);
        }

        return {
            restrict: 'A',
            //replace: true,
            require: 'ngModel',
            templateUrl: fileName,
            scope: {
                model: '=ngModel',
                minDate: '=minDate',
                maxDate: '=maxDate',
                locale: '=?locale'
            },
            link: function (scope, elem, attrs, ngModelCtrl) {

                var days = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31]
                var months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
                scope.localeOrder = ['months', 'days', 'years'];

                // params object is the main object to be modified. It is iterated by ng-repeat in the dom. 
                var params = {
                    days: {
                        name: 'days',
                        initLabel: 'Day',
                        options: []
                    },
                    months: {
                        name: 'months',
                        initLabel: 'Month',
                        options: [],
                    },
                    years: {
                        name: 'years',
                        initLabel: 'Year',
                        options: []
                    }
                };


                // setting up exceptions because of minDate, maxDate; 
                var minDate;
                var maxDate;

                // setting minDate
                if (scope.minDate && scope.minDate !== 'now') {

                    var tempMinDate;

                    if (typeof scope.minDate === 'number') {
                        // assume this is something like -100 or +100; 
                        if (scope.minDate > 0) {
                            tempMinDate = moment().add(scope.minDate, 'years');
                        } else if (scope.minDate < 0) {
                            tempMinDate = moment().subtract(Math.abs(scope.minDate), 'years');
                        } else {
                            tempMinDate = moment();
                        }
                    } else {
                        tempMinDate = moment(scope.minDate);
                    }


                    // setting it to minDate
                    minDate = tempMinDate;

                } else {
                    minDate = moment();
                }

                // setting maxDate. THIS IS NOT DRY, BUT A PASTE FROM SETTING minDate !
                if (scope.maxDate && scope.maxDate !== 'now') {

                    var tempMaxDate;

                    if (typeof scope.maxDate === 'number') {
                        // assume this is something like -100 or +100; 
                        if (scope.maxDate > 0) {
                            tempMaxDate = moment().add(scope.maxDate, 'years');
                        } else if (scope.maxDate < 0) {
                            tempMaxDate = moment().subtract(Math.abs(scope.maxDate), 'years');
                        } else {
                            tempMaxDate = moment();
                        }
                    } else {
                        tempMaxDate = moment(scope.maxDate);
                    }


                    // setting it to maxDate
                    maxDate = tempMaxDate;

                } else {
                    maxDate = moment();
                }

                // copying scope.options, which is used in view.
                scope.options = angular.copy(params);

                // holder for date object, modified by scope.select(). Every change the method setupModel() is called, a new Date is created from this. 
                scope.date = {};

                // Select the value; 
                scope.select = function (typeString, option) {

                    if (option.disabled === undefined || option.disabled !== true) {
                        scope.date[typeString] = option.value;
                        calcAvailableDates(scope.date);
                        setupModel();
                    }
                };

                // recreate scope.options based on params and date input;
                function calcAvailableDates(dateObj) {

                    var maxYear = maxDate.get('years')
                    var minYear = minDate.get('years');
                    var maxMonth = maxDate.get('month');
                    var minMonth = minDate.get('month');
                    var maxDay = maxDate.get('date');
                    var minDay = minDate.get('date');

                    // CALCULATE YEARS
                    if (minDate !== maxDate) {

                        scope.options.years.options = [];
                        for (var i = maxYear; i >= minYear; i--) {

                            var yearObj = {
                                value: i,
                                available: true
                            };

                            if (dateObj && dateObj.years === i) {
                                yearObj.selected = true;
                            }

                            scope.options.years.options.push(yearObj);
                        }

                    } else {
                        // do something like assumptions, e.g. datepicker? 
                    }

                    // CALCULATE MONTHS
                    if (minDate !== maxDate) {

                        scope.options.months.options = [];

                        for (var i = 0; i < months.length; i++) {

                            var monthObj = {
                                value: months[i]
                            };

                            if (dateObj && dateObj.months === months[i]) {
                                monthObj.selected = true;
                            }

                            if (dateObj && dateObj.years) {
                                if (dateObj.years === minYear) {
                                    if (minMonth > i) {
                                        monthObj.disabled = true;
                                    }
                                } else if (dateObj.years === maxYear) {
                                    if (maxMonth < i) {
                                        monthObj.disabled = true;
                                    }
                                }
                            }

                            scope.options.months.options.push(monthObj);
                        }

                    } else {
                        // do something like assumptions, e.g. datepicker? 
                    }

                    // CALCULATE DAYS
                    if (minDate !== maxDate) {
                        scope.options.days.options = [];
                        if ((dateObj && dateObj.years && dateObj.months) || dateObj.months) {

                            var useYear;
                            if (dateObj.years) {
                                useYear = dateObj.years
                            } else {
                                useYear = moment().get('year');
                            }

                            var totalDaysMonth = moment({
                                years: useYear,
                                months: months.indexOf(dateObj.months)
                            }).endOf('month').get('date');

                            for (var i = 0; i < totalDaysMonth; i++) {

                                var dayObj = {}
                                dayObj.value = i + 1;

                                if (dateObj && dateObj.days && dateObj.days === i + 1) {
                                    dayObj.selected = true;
                                }

                                // setting values disabled when they're mindate < or > maxDate

                                if (dateObj.years && dateObj.months) {
                                    if (dateObj.years === minYear && months.indexOf(dateObj.months) === minMonth) {

                                        if (minDay > i) {
                                            dayObj.disabled = true;
                                        }
                                    } else if (dateObj.years === maxYear && months.indexOf(dateObj.months) === maxMonth) {

                                        if (maxDay < i) {
                                            dayObj.disabled = true;
                                        }
                                    }
                                }

                                scope.options.days.options.push(dayObj);

                            }
                        } else {

                            // only days available, just use 31 days. 
                            scope.options.days.options = [];
                            for (var i = 0; i < days.length; i++) {

                                var dayObj = {}
                                dayObj.value = i + 1;

                                if (dateObj && dateObj.days && dateObj.days === i + 1) {
                                    dayObj.selected = true;
                                }

                                scope.options.days.options.push(dayObj);
                            }
                        }

                    }

                }

                function setupModel() {

                    // Not setting before all values are available. 
                    if (scope.date.years !== undefined && scope.date.months !== undefined && scope.date.days !== undefined) {

                        var createDate = {
                            years: scope.date.years,
                            months: months.indexOf(scope.date.months),
                            date: scope.date.days,
                        };

                        createDate = moment.utc(createDate);
                        ngModelCtrl.$setViewValue(createDate)
                    }
                }

                // toView - what is transformed from model to view. 
                var toView = function (value) {

                    if (value !== undefined) {
                        var tempDate = moment(value);
                        calcAvailableDates({
                            years: tempDate.get('year'),
                            months: months[tempDate.get('months')],
                            days: tempDate.get('date')
                        });
                    } else {
                        calcAvailableDates();
                    }


                    if (value !== undefined) {
                        var createDate = moment(value);
                        if (createDate.isValid()) {

                            var obj = {};
                            obj.days = createDate.date();
                            obj.months = months[createDate.month()];
                            obj.years = createDate.year();

                            scope.date = obj;

                        }
                    } else {
                        scope.date = {};
                    }

                    setupModel();

                    return value;

                };


                // toModel - what is transformed from view to model (called by ngModelCtrl.$setViewValue(createDate))
                // in setupModel()
                var toModel = function (value) {

                    //console.log('toModel ', value)

                    if (value && value.isValid()) {
                        if ((value.isAfter(minDate) || minDate.isSame(value)) && (maxDate.isAfter(value) || maxDate.isSame(value))) {
                            ngModelCtrl.$setValidity('not-allowed', true);
                            return value.format();
                        } else {
                            ngModelCtrl.$setValidity('not-allowed', false);
                            return undefined;
                        }
                    } else {
                        return undefined;
                    }

                };

                // Pushing functions to $parsers and $formatters.
                ngModelCtrl.$parsers.push(toModel);
                ngModelCtrl.$formatters.push(toView);

            }
        }

    }
    ]);

    app.factory('DOBService', function () {
        var minimumAge = 4; var maximumAge = 70;
        var dob = {
            dayDefault: { name: "Day", value: "0" },
            monthDefault: { name: "Month", value: "0" },
            yearDefault: { name: "Year", value: "0" }
        };
        var factory = {
            getDays: function () {
                days = [{ name: "Day", value: "0" }];
                for (i = 1; i <= 31; i++) {
                    if (i <= 9) {
                        var val = '0' + i;
                    } else {
                        var val = i;
                    }
                    days.push({ name: i, value: i });
                }
                return days;
            },
            getMonths: function (data) {
                var monthNames = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
                months = [{ name: "Month", value: "0" }];
                for (i = 1; i <= 12; i++) {
                    if (i <= 9) {
                        var val = '0' + i;
                    } else {
                        var val = i;
                    }
                    months.push({ name: monthNames[i - 1], value: val });
                }
                if (data) {
                    var n = data.length;
                    for (j = n - 1; j >= 0; j--) {
                        months.splice(parseInt(data[j]), 1);
                    }
                }
                return months;
            },
            getYears: function (data) {
                years = [{ name: "Year", value: "0" }];
                var date = new Date();
                var year = date.getFullYear();
                var start = year - minimumAge;
                var count = start - maximumAge;
                for (i = start; i >= count; i--) {
                    years.push({ name: i, value: i });
                }
                if (data) {
                    var n = data.length;
                    for (j = n - 1; j >= 0; j--) {
                        years.splice(parseInt(data[j]), 1);
                    }
                }
                return years;
            },
            changeDay: function (value, done) {
                data = [];
                if (value >= 1 && value <= 29) {
                    data = [];
                } else if (value == 30) {
                    data = ['02'];
                } else if (value == 31) {
                    data = ['02', '04', '06', '09', '11'];
                }
                done(null, data);
            },
            changeMonth: function (obj, done) {
                data = [];
                if (obj.day == 29 && obj.month == '02') {
                    var years = factory.getYears();
                    var index = 0;
                    for (var item in years) {
                        var leap = !((years[item].value % 4) || (!(years[item].value % 100) && (years[item].value % 400)));
                        if (leap === false) {
                            data.push(index);
                        }
                        index++;
                    }
                }
                done(null, data);
            }
        }
        return factory;
    });


})(angular.module('AccountModule'));

