//*********** AngularJS Common Module *************//
(function () {
    //var app = angular.module('MobileViewCommonModule', ['blockUI', 'inform', 'showdown', 'ngAnimate']);
    var app = angular.module('MobileViewCommonModule', ['inform']);
    app.constant("PPN_APP_VERSION", {
        "FileVersion": "7284",
        "AppVersion": "1.1.10",
        "LastUpdatedDateInLive": "May 18, 2017",
        "LastUpdatedDateInDev": "May 18, 2017"
    });
    app.factory('API', ['$http', '$q', '$timeout', 'inform', '$rootScope', function ($http, $q, $timeout, inform, $rootScope) {
        function makeRequest(verb, uri, data, config) {
            var defer = $q.defer();
            verb = verb.toLowerCase();
            //var isBlockEnabled = false;
            //var startBlockUI = function () {
            //    if (config.ShowLoader == true) {
            //        isBlockEnabled = true;
            //        $('.block-ui-overlay').css({ 'position': 'fixed' });
            //        $('.block-ui-message').css({ 'position': 'fixed' });
            //        commonBlock.start(config.LoaderText);
            //    }
            //}
            //var stopBlockUI = function () {
            //    if (isBlockEnabled) {
            //        $timeout(function () {
            //            commonBlock.stop();
            //            isBlockEnabled = false;
            //        }, 500);
            //        // to fix the visual shift of loading message
            //        $timeout(function () {
            //            $('.block-ui-overlay').css({ 'position': 'relative' });
            //            $('.block-ui-message').css({ 'position': 'relative' });
            //        }, 1000);
            //    }
            //}
            //startBlockUI();

            var isLodingEnabled = false;
            var startLoadingUI = function () {
                if (config.ShowLoader == true) {
                    isLodingEnabled = true;
                    $rootScope.layout.loading = true;
                }
            };
            var stopLoadingUI = function () {
                if (isLodingEnabled) {
                    $timeout(function () {
                        $rootScope.layout.loading = false;
                        isLodingEnabled = false;
                    }, 1000);
                }
            };
            startLoadingUI();
            //start with the uri
            var httpArgs = [apiURL + uri];
            if (verb.match(/post|put/)) {
                httpArgs.push(data);
            }
            $http[verb].apply(null, httpArgs)
            .success(function (data, status) {
                defer.resolve(data);
                global.mvapiSuccessHandler(data, status, verb, inform, config, uri);
                stopLoadingUI();
            })
            .error(function (data, status) {
                global.mvapiErrorHandler(data, status, inform);
                stopLoadingUI();
                defer.reject(data);
            });
            return defer.promise;
        }
        function getWithParams(uri, params, config) {
            var defer = $q.defer();
            var isLodingEnabled = false;
            var startLoadingUI = function () {
                if (config.ShowLoader == true) {
                    isLodingEnabled = true;
                    $rootScope.layout.loading = true;
                }
            };
            var stopLoadingUI = function () {
                if (isLodingEnabled) {
                    $timeout(function () {
                        $rootScope.layout.loading = false;
                        isLodingEnabled = false;
                    }, 1000);
                }
            };
            startLoadingUI();
            $http({
                url: apiURL + uri,
                method: 'GET',
                params: params
            }).success(function (data, status) {
                defer.resolve(data);
                stopLoadingUI();
            })
            .error(function (data, status) {
                if (status === 401) {
                    $.get(apiURL + '/Values/GetCurrentDate').success(function (data) {
                        inform.add('Network error (' + status + '): ' + data, { "type": "danger", "ttl": 3000 });
                        global.errorMessageShowTypeDanger('Network error (' + status + '): ' + data);
                    });
                }
                else if (status === 400) {
                    if (typeof data === 'object' && data['IsError'] === true) {
                        var html = '';
                        for (var i = 0; i < data['Message'].length; i++) {
                            html += data['Message'][i].Value + '<br/>';
                        }
                        inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        global.errorMessageShowTypeDanger(html);
                    }
                    else if (typeof data === 'object' && data['Error'] === true) {
                        inform.add(data['Message'], { "type": "danger", "ttl": 0, "html": true });
                        global.errorMessageShowTypeDanger(data['Message']);
                    }
                    else {
                        var error = global.parseError(data);
                        var html = '';
                        for (var i = 0; i < error.length; i++) {
                            html += error[i] + '<br>';
                        }
                        if (html === '') {
                            html = 'Error (400): An error have occurred. Please try again later.';
                        }
                        inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        global.errorMessageShowTypeDanger(html);
                    }
                }
                else if (status === 500) {
                    inform.add('Network error (' + status + '): ' + data.Message, { "type": "danger", "ttl": 3000 });
                    global.errorMessageShowTypeDanger('Network error (' + status + '): ' + data.Message);
                }
                stopLoadingUI();
                defer.reject(status);
            });
            return defer.promise;;
        };
        return {
            get: function (uri, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, false), // BlockUI
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Loading.."), // BlockUI text
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, false), // InformJS onsuccess
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true), // InformJS onerror
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Loaded successfully..") // InformJS success text
                };
                return makeRequest('get', uri, null, config);
            },
            post: function (uri, data, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, true),
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Updating.."),
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, true),
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true),
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Updated successfully.."),
                    HideSuccessMsgForMsgCodes: global.replaceNullOrUndefined(config.HideSuccessMsgForMsgCodes, [])

                }
                return makeRequest('post', uri, data, config);
            },
            put: function (uri, data, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, true),
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Updating.."),
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, true),
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true),
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Updated successfully..")
                };
                return makeRequest('put', uri, data, config);
            },
            delete: function (uri, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, true),
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Deleting.."),
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, true),
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true),
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Deleted successfully..")
                };
                return makeRequest('delete', uri, null, config);
            },
            getWithParams: function (uri, params, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, false), // BlockUI
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Loading.."), // BlockUI text
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, false), // InformJS onsuccess
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true), // InformJS onerror
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Loaded successfully..") // InformJS success text
                };
                return getWithParams(uri, params, config);
            }
        };
    }]);
    app.factory('CommonLookupService', ['API', '$timeout', function (API, $timeout) {
        var lookupService = {
            gradYearLookupForMessage: function (min, max) {
                var currentYear = (new Date()).getFullYear();
                var years = [];
                if (!min || isNaN(min)) {
                    min = currentYear - 10;
                }
                if (!max || isNaN(max)) {
                    max = currentYear + 20;
                }
                for (var i = min; i <= max; i++) {
                    years.push({
                        Id: i, //parseInt(i.toString().substring(2, 4)),
                        Value: i
                    });
                }
                return years;
            },
            validYearLookupForCreditCard: function (min, max) {
                var currentYear = (new Date()).getFullYear();
                var years = [];
                if (!min || isNaN(min)) {
                    min = currentYear;
                }
                if (!max || isNaN(max)) {
                    max = currentYear + 20;
                }
                for (var i = min; i <= max; i++) {
                    years.push({
                        Id: parseInt(i.toString().substring(2, 4)),
                        Value: i
                    });
                }
                return years;
            }
        };
        return lookupService;
    }]);
    app.directive("ngIncludePartial", ["$compile", "PPN_APP_VERSION", function ($compile, PPN_APP_VERSION) {
        return {
            link: function (scope, element, attrs) {

                var html = "<div ng-include src=\"'" + attrs.src + '?v=' + PPN_APP_VERSION.FileVersion + "'\"></div>";
                element.replaceWith($compile(html)(scope));
            }
        }
    }]);

    // groupBy filter for angular 1.3
    app.filter('groupBy', ['filterStabilize', function (stabilize) {
        return stabilize(function (data, key) {
            if (!(data && key)) return;
            var result = {};
            for (var i = 0; i < data.length; i++) {
                if (!result[data[i][key]])
                    result[data[i][key]] = [];
                result[data[i][key]].push(data[i])
            }
            return result;
        });
    }]);

    // dependency for groupBy filter
    app.factory('filterStabilize', [
      'memoize',
      function (memoize) {
          function service(fn) {
              function filter() {
                  var args = [].slice.call(arguments);
                  // always pass a copy of the args so that the original input can't be modified
                  args = angular.copy(args);
                  // return the `fn` return value or input reference (makes `fn` return optional)
                  var filtered = fn.apply(this, args) || args[0];
                  return filtered;
              }
              var memoized = memoize(filter);
              return memoized;
          }
          return service;
      }
    ]);

    // dependency for groupBy filter
    app.factory('memoize', [
      function () {
          function service() {
              return memoizeFactory.apply(this, arguments);
          }
          function memoizeFactory(fn) {
              var cache = {};
              function memoized() {
                  var args = [].slice.call(arguments);
                  var key = JSON.stringify(args);
                  var fromCache = cache[key];
                  if (fromCache) {
                      return fromCache;
                  }
                  cache[key] = fn.apply(this, arguments);
                  return cache[key];
              }
              return memoized;
          }
          return service;
      }
    ]);

    app.directive('resizeSrc', [function () {
        return {
            restrict: 'A',
            scope: {
                callback: '&'
            },
            link: function (scope, elem, attrs) {
                elem.attr('src', scope.callback());
            }
        };
    }])

    app.directive('resizeSrccrop', [function () {
        return {
            restrict: 'A',
            link: function (scope, elem, attrs) {
                if (attrs.srcimage && attrs.resizewidth && attrs.resizeheight) {
                    var imgUrl = apiBaseURL + '/ImageCrop/Index?filename=' + attrs.srcimage + '&w=' + attrs.resizewidth + '&h=' + attrs.resizeheight;
                    elem.attr('src', imgUrl);
                } else {
                    elem.attr('src', "");
                }
            }
        };
    }])

    app.directive('ppnCounter', [function () {
        return {
            restrict: "AE",
            scope: {
                value: "=",
                step: "=",
                min: "=",
                max: "=",
                ondecrease: "&",
                onincrease: "&",
                increaserule: "&",
                decreaserule: "&",
                hidebtnplus: "=",
                hidebtnminus: "="
            },
            replace: true,
            template:
            '<div class="counter-field clearfix">' +
                '<button class="counter-minus btn pull-left" ng-click="decreaseCounter()" ng-hide="hidebtnplus">' +
                    '<i class="fa fa-fw fa-minus"></i>' +
                '</button>' +
                '<div class="counter-body pull-left"> <span>SET</span> {{value}}</div>' +
                '<button class="counter-plus btn pull-left" ng-click="increaseCounter()" ng-hide="hidebtnminus">' +
                    '<i class="fa fa-fw fa-plus"></i>' +
                '</button>' +
            '</div>',
            link: function (scope, elem, attrs) {
                var step = scope.step || 1;
                var min = scope.min || 0;
                var max = scope.max || Infinity;
                scope.value = scope.value || 0;
                var addRule = true;
                var removeRule = true;

                scope.decreaseCounter = function () {
                    if (attrs.decreaserule) {
                        removeRule = scope.decreaserule();
                    }
                    if (removeRule) {
                        if ((scope.value - step) >= min) {
                            scope.value = scope.value - step;
                            if (!angular.isUndefined(attrs.ondecrease)) {
                                scope.ondecrease();
                            }
                        }
                    }
                }
                scope.increaseCounter = function () {
                    if (attrs.increaserule) {
                        addRule = scope.increaserule();
                    }
                    if (addRule) {
                        if ((scope.value + step) <= max) {
                            scope.value = scope.value + step;
                            if (!angular.isUndefined(attrs.onincrease)) {
                                scope.onincrease();
                            }
                        }
                    }
                }
            }
        }

    }]);

    app.directive('monthOptions', [function () {
        return {
            restrict: 'A',
            template:
                '<option value="1">Jan</option>' +
                '<option value="2">Feb</option>' +
                '<option value="3">Mar</option>' +
                '<option value="4">Apr</option>' +
                '<option value="5">May</option>' +
                '<option value="6">Jun</option>' +
                '<option value="7">Jul</option>' +
                '<option value="8">Aug</option>' +
                '<option value="9">Sep</option>' +
                '<option value="10">Oct</option>' +
                '<option value="11">Nov</option>' +
                '<option value="12">Dec</option>'
        }
    }]);

    app.directive('switchyesno', [function () {
        return {
            restrict: 'C',
            replace: true,
            scope: { value: '=yesnoModel' },
            template: '<label class="switch switch-flat"> <input class="switch-input" type="checkbox" ng-model="value" /><span class="switch-label" data-on="Yes" data-off="No"></span> <span class="switch-handle"></span></label>',
            link: function (scope, element, attrs) {

            }
        }
    }]);

})();