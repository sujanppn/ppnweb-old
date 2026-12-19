(function () {

    //Backup file-12

    window.localStorage = window.localStorage || {};
    try {
        new customAlert();
    }
    catch (e) {
        //console.log(e);
    }
    //custom alert and custom comfirmation dialog
    var app = angular.module('MobileViewModule', [
        'ngRoute',
        'MobileViewCommonModule',
        'credit-cards'
        //'toggle-switch'
        // 'youtube-embed'
    ]);
    var baseUrl = $('base').first().attr("href");
    app.constant('baseUrl', baseUrl);

    app.run(['$http', '$rootScope', '$location', '$route', '$timeout', function ($http, $rootScope, $location, $route, $timeout) {
        try {
            if (GlbTokenValue) {
                $http.defaults.headers.common.Authorization = GlbTokenValue;
            } else {
                $http.defaults.headers.common.Authorization = 'Bearer ' + GlbTokenValue;
            }

        } catch (e) {
            // console.log(e);
        }

        $rootScope.config = {};
        $rootScope.config.app_url = $location.url();
        $rootScope.config.app_path = $location.path();
        $rootScope.layout = {};
        $rootScope.layout.loading = false;

        $rootScope.$on('$routeChangeStart', function () {
            //show loading gif
            $timeout(function () {
                //console.log($rootScope.config.app_path);
                //alert($rootScope.config.app_path);
                if ($rootScope.config.app_path.indexOf("/eventdetail/") !== -1) {
                   // $rootScope.layout.loading = true;
                }
            });
        });
        $rootScope.$on('$routeChangeSuccess', function () {
            //hide loading gif
            $timeout(function () {
                //$rootScope.layout.loading = false;
                //for buttons width control
                setTimeout(function () {
                    var btnNo = $('.read-only-btn-set').find('.btn').length;

                    if (btnNo > 2) {
                        $.each($('.read-only-btn-set').find('.btn'), function (k, v) {
                            if (k == 0) {
                                $(this).css({ 'max-width': '48%', 'float': 'left' });
                            } else {
                                $(this).css({ 'max-width': '48%', 'float': 'right' });
                            }

                            if (k == 1) {
                                return false;
                            }
                        });
                    }
                }, 2000);

                function openUrl(a) {
                    try {
                        // PPN.openLinkInDefBrowser(a);

                        var objapp = {
                            FunctionName: "openLinkInDefBrowser",
                            EventMetaId: "",
                            EventTitle: "",
                            SurveyId: "",
                            Url: a,
                            IsFromPushNotification: window.isFromPushNotification || ""
                        };
                        PPN.exitWebView(JSON.stringify(objapp));
                    } catch (e) {
                        //
                    }
                }


            }, 1000);
        });
        $rootScope.$on('$routeChangeError', function () {
            // $rootScope.layout.loading = false;
        });

    }]);

    app.filter('currencyFormat', [function () {
        return function (input, symbol) {
            if (isNaN(input)) {
                return input;
            } else {
                symbol = symbol || '$';
                if (input >= 0) {
                    return symbol + input;
                }
                else {
                    return '-' + symbol + (input * -1);
                }
            }
        };
    }]);

    app.filter('to_trusted', ['$sce', function ($sce) {
        return function (text) {
            return $sce.trustAsHtml(text);
        };
    }]);

    app.factory('sharedDataService', [function () {
        var formData = {};
        return {
            getData: function () {
                //You could also return specific attribute of the form data instead
                //of the entire data
                return formData;
            },
            setData: function (newFormData) {
                //You could also set specific attribute of the form data instead
                formData = newFormData;
            },
            resetData: function () {
                //To be called when the data stored needs to be discarded
                formData = {};
            }
        };
    }]);

    app.factory('groupEventDataService', [function () {
        var groupEvents = [];

        return {
            getEventListData: function () {
                //You could also return specific attribute of the form data instead
                //of the entire data
                return groupEvents;
            },
            setEventListData: function (newFormData) {
                //You could also set specific attribute of the form data instead
                groupEvents = newFormData;
                //  alert(JSON.stringify(groupEvents));
            },
            resetEventListData: function () {
                //To be called when the data stored needs to be discarded
                groupEvents = [];
            }
        };
    }]);

    app.factory('sharedEventDataService', [function () {
        var formData = {};

        return {
            getData: function () {
                //You could also return specific attribute of the form data instead
                //of the entire data
                return formData;
            },
            setData: function (newFormData) {
                //You could also set specific attribute of the form data instead
                formData = newFormData;
            },
            resetData: function () {
                //To be called when the data stored needs to be discarded
                formData = {};
            }
        };
    }]);

    app.directive('datepicker', [function () {
        return {
            restrict: 'A',
            controller: 'datepickerCtrl',
            controllerAs: 'dp',
            templateUrl: baseURL + '/MobileViewAngularAppV2/src/MobileView/views/datepicker.html',
            scope: {
                'value': '='
            },
            link: function (scope, element, attribute) {
            }
        };
    }]);

    app.controller('datepickerCtrl', ['$scope', function ($scope) {
        $('.date').datepicker({ autoclose: true, todayHighlight: true });
        var inputDate = new Date(moment($scope.value).format('MM/DD/YYYY'));
        $scope.value = moment(inputDate).format("MM/DD/YYYY");
        $('.date').datepicker('setDate', inputDate);
        $scope.$watch('value', function (newVal) {
        });
    }]);


    app.directive("formatDate", function () {
        return {
            require: 'ngModel',
            link: function (scope, elem, attr, modelCtrl) {
                modelCtrl.$formatters.push(function (modelValue) {
                    return new Date(modelValue);
                });
            }
        };
    });


    app.filter('yesNo', [function () {
        return function (boolean) {
            return boolean ? 'Yes' : 'No';
        };
    }]);

    app.directive('scrolly', [function () {
        return {
            restrict: 'A',
            link: function (scope, element, attrs) {
                var raw = element[0];
                //console.log('loading directive');
                //console.log('in scroll');
                element.bind('scroll', function () {
                    // console.log('in scroll');
                    // console.log(raw.scrollTop + raw.offsetHeight);
                    // console.log(raw.scrollHeight);
                    if (raw.scrollTop + raw.offsetHeight >= raw.scrollHeight) {
                        // console.log("I am at the bottom");
                        scope.$apply(attrs.scrolly);
                    }
                });

                element.bind("scrollstart", function () {
                    if (raw.scrollTop + raw.offsetHeight >= raw.scrollHeight) {
                        // console.log("I am at the bottom");
                        scope.$apply(attrs.scrolly);
                    }
                }, false);
            }
        };
    }]);

})();
/*function TryParseInt(str, defaultValue) {
    var retValue = defaultValue;
    if (str !== null) {
        if (str.length > 0) {
            if (!isNaN(str)) {
                retValue = parseInt(str);
            }
        }
    }
    return retValue;
}*/