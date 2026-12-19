

//*********** AngularJS Common Module *************//

(function () {
    "use strict";
    var app = angular.module('CommonModule', ['blockUI', 'inform', 'showdown', 'ngAnimate', 'angularFileUpload']);

    app.constant("PPN_APP_VERSION", {
        "FileVersion": "2021.07.07.04.29.49", // To fix cache issue of partial pages/templates, change "FileVersion"
        "LiveUpdatedOn": "November 14, 2019",
        "DevUpdatedOn": "Dec 25, 2017"
    });


    app.filter('trim', function () {
        return function (value) {
            if (!angular.isString(value)) {
                return value;
            }
            return value.replace(/^\s+|\s+$/g, ''); // you could use .trim, but it's not going to work in IE<9
        };
	});

	app.filter('timezone', function () {

		return function (val, offset) {
			if (val !== null && val.length > 16) {
				return val.substring(0, 16);
			}
			return val;
		};
	});

    app.directive('ngEnter', [function () {
        return function (scope, element, attrs) {
            element.bind("keydown keypress", function (event) {
                if (event.which === 13) {
                    scope.$apply(function () {
                        scope.$eval(attrs.ngEnter);
                    });
                    event.preventDefault();
                }
            });
        };
    }]);

    app.filter('yesNo', function () {
        return function (input) {
            return input ? 'Yes' : 'No';
        };
    });

    app.directive('isNumber', function () {
        return {
            require: 'ngModel',
            link: function (scope, element, attrs, ngModel) {
                element.bind("keydown keypress", function (event) {
                    if (event.which === 32) {
                        event.returnValue = false;
                        return false;
                    }
                });
                scope.$watch(attrs.ngModel, function (newValue, oldValue) {
                    var arr = String(newValue).split("");
                    if (arr.length === 0) return;
                    if (arr.length === 1 && (arr[0] == '-' || arr[0] === '.')) return;
                    if (arr.length === 2 && newValue === '-.') return;
                    if (isNaN(newValue)) {
                        //scope.wks.number = oldValue;
                        ngModel.$setViewValue(oldValue);
                        ngModel.$render();
                    }
                });

            }
        };
    });



    app.filter('dayHrsMinDateFilter', ['$filter',
        function ($filter) {
            return function (input) {

                // set minutes to seconds
                var seconds = input * 60

                // calculate (and subtract) whole days
                var days = Math.floor(seconds / 86400);
                seconds -= days * 86400;

                // calculate (and subtract) whole hours
                var hours = Math.floor(seconds / 3600) % 24;
                seconds -= hours * 3600;

                // calculate (and subtract) whole minutes
                var minutes = Math.floor(seconds / 60) % 60;

                return days + ' Day ' + hours + ' Hrs ' + minutes + ' Min ';

                //if (days) {
                //    return days + ' Day ' + hours + ' Hrs ' + minutes + ' Min ';
                //}
                //else {
                //    return hours + ' Hrs ' + minutes + ' Min ';
                //}
            };
        }]);

    app.filter('formatHrsAndMinAndSec', ['$filter',
        function ($filter) {
            return function (input) {
                function z(n) { return (n < 10 ? '0' : '') + n; }
                var seconds = input % 60;
                var minutes = Math.floor(input % 3600 / 60);
                var hours = Math.floor(input / 3600);

                //console.log(seconds);
                //console.log(minutes);
                //console.log(hours);

                if (hours && minutes && seconds) {
                    return (z(hours) + ' Hrs ' + z(minutes) + ' Min ' + z(seconds)) + ' Sec';
                }
                if (hours && minutes && !seconds) {
                    return (z(hours) + ' Hrs ' + z(minutes) + ' Min ') + '';
                }
                if (hours && !minutes && !seconds) {
                    return z(hours) + ' Hrs ' + '';
                }

                if (minutes && !hours && !seconds) {
                    return z(minutes) + ' Min ' + '';
                }
            };
        }]);

    app.directive('validNumber', function () {
        return {
            require: '?ngModel',
            link: function (scope, element, attrs, ngModelCtrl) {
                if (!ngModelCtrl) {
                    return;
                }

                ngModelCtrl.$parsers.push(function (val) {
                    if (angular.isUndefined(val)) {
                        val = '';
                    }

                    var clean = val.replace(/[^-0-9\.]/g, '');
                    var negativeCheck = clean.split('-');
                    var decimalCheck = clean.split('.');
                    if (!angular.isUndefined(negativeCheck[1])) {
                        negativeCheck[1] = negativeCheck[1].slice(0, negativeCheck[1].length);
                        clean = negativeCheck[0] + '-' + negativeCheck[1];
                        if (negativeCheck[0].length > 0) {
                            clean = negativeCheck[0];
                        }

                    }

                    if (!angular.isUndefined(decimalCheck[1])) {
                        decimalCheck[1] = decimalCheck[1].slice(0, 2);
                        clean = decimalCheck[0] + '.' + decimalCheck[1];
                    }

                    if (val !== clean) {
                        ngModelCtrl.$setViewValue(clean);
                        ngModelCtrl.$render();
                    }
                    return clean;
                });

                element.bind('keypress', function (event) {
                    if (event.keyCode === 32) {
                        event.preventDefault();
                    }
                });
            }
        };
	});

	app.directive('stringToNumber', function () {
		return {
			require: 'ngModel',
			link: function (scope, element, attrs, ngModel) {
				ngModel.$parsers.push(function (value) {
					return '' + value;
				});
                ngModel.$formatters.push(function (value) {
                    var tempVal = value.replace(/\,/g, ''); // Done to remove comma (,) to prevent formatting issue during parseFloat
                    return parseFloat(tempVal);
				});
			}
		};
	});

    app.directive('footableLoadDirective', [function () {
        return function (scope, element) {
            var elem = $(element).parent().parent();
            if (scope.$last && !elem.hasClass('footable-loaded')) {
                elem.footable();
            }
            var footableObject = elem.data('footable');
            if (footableObject !== undefined) {
                footableObject.appendRow($(element));
            }

        };
    }]);

    // for Plus(+), minus(-) button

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
                hidebtnminus: "=",
                innerlabel: "="
            },
            replace: true,
            template:
                '<div class="counter-field clearfix">' +
                '<button class="counter-minus btn pull-left" ng-click="decreaseCounter()" ng-hide="hidebtnplus">' +
                '<i class="fa fa-fw fa-minus"></i>' +
                '</button>' +
                '<div class="counter-body pull-left">{{innerlabel}}{{value}}</div>' +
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

                if (!scope.innerlabel) {
                    //scope.label = "";
                }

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
                };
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
                };
            }
        };

    }]);

    app.factory('API', ['$http', '$q', 'blockUI', '$timeout', 'inform','$upload', function ($http, $q, blockUI, $timeout, inform,$upload) {

        var commonBlock = blockUI.instances.get('commonBlockUI');
        // var isBlockEnabled = false;

        function makeRequest(verb, uri, data, config) {
            var defer = $q.defer();
            verb = verb.toLowerCase();
            var isBlockEnabled = false;

            var startBlockUI = function () {
                if (config.ShowLoader == true) {
                    isBlockEnabled = true;
                    $('.block-ui-overlay').css({ 'position': 'fixed' });
                    $('.block-ui-message').css({ 'position': 'fixed' });
                    commonBlock.start(config.LoaderText);
                }
            };

            var stopBlockUI = function () {
                if (isBlockEnabled) {
                    $timeout(function () {
                        commonBlock.stop();
                        isBlockEnabled = false;
                    }, 500);
                    // to fix the visual shift of loading message
                    $timeout(function () {
                        $('.block-ui-overlay').css({ 'position': 'relative' });
                        $('.block-ui-message').css({ 'position': 'relative' });
                    }, 1000);
                }
            }

            startBlockUI();

            //start with the uri
            var httpArgs = [apiURL + uri];
            if (verb.match(/post|put/)) {
                httpArgs.push(data);
            }

            $http[verb].apply(null, httpArgs)
                .success(function (data, status) {
                    defer.resolve(data);
                    global.apiSuccessHandler(data, status, verb, inform, config, uri);
                    stopBlockUI();
                })
                .error(function (data, status) {
                    global.apiErrorHandler(data, status, inform, config);
                    stopBlockUI();
                    defer.reject(data);
                });
            return defer.promise;
        }

        function makeRequestUpload(uri, data, file, config) {
            var defer = $q.defer();
            //verb = verb.toLowerCase();
            var isBlockEnabled = false;

            var startBlockUI = function () {
                if (config.ShowLoader === true) {
                    isBlockEnabled = true;
                    $('.block-ui-overlay').css({ 'position': 'fixed' });
                    $('.block-ui-message').css({ 'position': 'fixed' });
                    commonBlock.start(config.LoaderText);
                }
            };

            var stopBlockUI = function () {
                if (isBlockEnabled) {
                    $timeout(function () {
                        commonBlock.stop();
                        isBlockEnabled = false;
                    }, 500);
                    // to fix the visual shift of loading message
                    $timeout(function () {
                        $('.block-ui-overlay').css({ 'position': 'relative' });
                        $('.block-ui-message').css({ 'position': 'relative' });
                    }, 1000);
                }
            };

            startBlockUI();
            $upload.upload({
                url: apiURL + uri, // webapi url
                method: "POST",
                data: { fileUploadObj: data },
                file: file
            }).progress(function (evt) {
                // get upload percentage
                console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
            }).success(function (data, status, headers, config) {
                defer.resolve(data);
                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                stopBlockUI();
            }).error(function (data, status, headers, config) {
                console.log(JSON.stringify(data));
                stopBlockUI();
                var html = '';
                if (data && data['Message']) {
                    angular.forEach(data['Message'], function (item, key) {
                        html += item.Value + '<br/>';
                    });
                } else {
                    html += data + '<br/>';
                }
                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                defer.reject(data);
            });
            return defer.promise;
        }

        function getWithParams(uri, params, config) {

            var defer = $q.defer();
            var isBlockEnabled = false;

            var startBlockUI = function () {
                if (config.ShowLoader == true) {
                    isBlockEnabled = true;
                    $('.block-ui-overlay').css({ 'position': 'fixed' });
                    $('.block-ui-message').css({ 'position': 'fixed' });
                    commonBlock.start(config.LoaderText);
                }
            };

            var stopBlockUI = function () {
                if (isBlockEnabled) {
                    $timeout(function () {
                        commonBlock.stop();
                        isBlockEnabled = false;
                    }, 500);
                    // to fix the visual shift of loading message
                    $timeout(function () {
                        $('.block-ui-overlay').css({ 'position': 'relative' });
                        $('.block-ui-message').css({ 'position': 'relative' });
                    }, 1000);
                }
            };

            startBlockUI();

            $http({
                url: apiURL + uri,
                method: 'GET',
                params: params
            }).success(function (data, status) {
                defer.resolve(data);
                stopBlockUI();
            })
                .error(function (data, status) {
                    if (status === 401) {
                        $.get(apiURL + '/Values/GetCurrentDate').success(function (data) {
                            if (moment(data) > moment(localStorage._TokenExpires)) {
                                if (global.requestRefreshToken) {
                                    global.renewToken();
                                }
                            }
                            else {
                                //Redirect to Unauthorized page OR post unauthorized message
                                inform.add('Your session has expired. Please log in again', { "type": "danger", "ttl": 3000 });
                                // inform.add('Network error (' + status + '): ' + data, { "type": "danger", "ttl": 3000 });
                            }
                        });
                    }
                    else if (status === 400) {

                        if (typeof data === 'object' && data['IsError'] === true) {
                            var html = '';
                            for (var i = 0; i < data['Message'].length; i++) {
                                html += data['Message'][i].Value + '<br/>';
                            }
                            if (html === '') {
                                html = 'Sorry! an error occurred. Please try again later.';
                            }
                            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        }
                        else if (typeof data === 'object' && data['Error'] === true) {
                            inform.add(data['Message'], { "type": "danger", "ttl": 0, "html": true });
                        }
                        else {
                            var error = global.parseError(data);
                            var htmlContent = '';
                            for (var j = 0; j < error.length; j++) {
                                htmlContent += error[j] + '<br>';
                            }
                            if (htmlContent === '') {
                                htmlContent = 'Sorry! an error occurred. Please try again later.';
                            }
                            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        }
                    }
                    else if (status === 500) {
                        inform.add('Sorry! an error occurred. Please try again later.', { "type": "danger", "ttl": 3000 });
                    }
                    stopBlockUI();
                    defer.reject(data);
                });

            return defer.promise;
        }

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
                    InformTimeout: global.replaceNullOrUndefined(config.InformTimeout, 0),
                    HideSuccessMsgForMsgCodes: global.replaceNullOrUndefined(config.HideSuccessMsgForMsgCodes, [])
                };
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
            },
            upload: function (uri, data, file, config) {
                config = config || {};
                config = {
                    ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, true),
                    LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Updating.."),
                    ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, true),
                    ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true),
                    DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Updated successfully.."),
                    InformTimeout: global.replaceNullOrUndefined(config.InformTimeout, 0),
                    HideSuccessMsgForMsgCodes: global.replaceNullOrUndefined(config.HideSuccessMsgForMsgCodes, [])
                };
                return makeRequestUpload(uri, data, file, config);
            }
        };

    }]);


    //app.factory('APIFile', ['$http', '$q', 'blockUI', '$timeout', 'inform', '$upload', function ($http, $q, blockUI, $timeout, inform, $upload) {

    //    var commonBlock = blockUI.instances.get('commonBlockUI');
    //    // var isBlockEnabled = false;

    //    function makeRequestUpload(uri, data, file, config) {
    //        var defer = $q.defer();
    //        //verb = verb.toLowerCase();
    //        var isBlockEnabled = false;

    //        var startBlockUI = function () {
    //            if (config.ShowLoader === true) {
    //                isBlockEnabled = true;
    //                $('.block-ui-overlay').css({ 'position': 'fixed' });
    //                $('.block-ui-message').css({ 'position': 'fixed' });
    //                commonBlock.start(config.LoaderText);
    //            }
    //        };

    //        var stopBlockUI = function () {
    //            if (isBlockEnabled) {
    //                $timeout(function () {
    //                    commonBlock.stop();
    //                    isBlockEnabled = false;
    //                }, 500);
    //                // to fix the visual shift of loading message
    //                $timeout(function () {
    //                    $('.block-ui-overlay').css({ 'position': 'relative' });
    //                    $('.block-ui-message').css({ 'position': 'relative' });
    //                }, 1000);
    //            }
    //        };

    //        startBlockUI();

    //        // //start with the uri
    //        //var httpArgs = [apiURL + uri];
    //        //if (verb.match(/post|put/)) {
    //        //    httpArgs.push(data);
    //        //}
    //        //$http[verb].apply(null, httpArgs)
    //        //    .success(function (data, status) {
    //        //        defer.resolve(data);
    //        //        global.apiSuccessHandler(data, status, verb, inform, config, uri);
    //        //        stopBlockUI();
    //        //    })
    //        //    .error(function (data, status) {
    //        //        global.apiErrorHandler(data, status, inform, config);
    //        //        stopBlockUI();
    //        //        defer.reject(data);
    //        //    });

    //        $upload.upload({
    //            url: apiURL + uri, // webapi url
    //            method: "POST",
    //            data: { fileUploadObj: data },
    //            file: file
    //        }).progress(function (evt) {
    //            // get upload percentage
    //            console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
    //        }).success(function (data, status, headers, config) {
    //            defer.resolve(data);
    //            inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
    //            stopBlockUI();
    //        }).error(function (data, status, headers, config) {
    //            console.log(JSON.stringify(data));
    //            stopBlockUI();
    //            var html = '';
    //            if (data && data['Message']) {
    //                angular.forEach(data['Message'], function (item, key) {
    //                    html += item.Value + '<br/>';
    //                });
    //            } else {
    //                html += data + '<br/>';
    //            }
    //            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
    //            defer.reject(data);
    //        });
    //        return defer.promise;
    //    }

    //    return {
    //        upload: function (uri, data, file, config) {
    //            config = config || {};
    //            config = {
    //                ShowLoader: global.replaceNullOrUndefined(config.ShowLoader, true),
    //                LoaderText: global.replaceNullOrUndefined(config.LoaderText, "Updating.."),
    //                ShowSuccessMessage: global.replaceNullOrUndefined(config.ShowSuccessMessage, true),
    //                ShowErrorMessage: global.replaceNullOrUndefined(config.ShowErrorMessage, true),
    //                DefaultSuccessMessage: global.replaceNullOrUndefined(config.DefaultSuccessMessage, "Updated successfully.."),
    //                InformTimeout: global.replaceNullOrUndefined(config.InformTimeout, 0),
    //                HideSuccessMsgForMsgCodes: global.replaceNullOrUndefined(config.HideSuccessMsgForMsgCodes, [])
    //            };
    //            return makeRequestUpload(uri, data, file, config);
    //        }
    //    };

    //}]);

    app.factory('PlayerParent', ['$http', 'API', '$q', '$timeout', function ($http, API, $q, $timeout) {
        var service = {
            getChildList: function (userType) {
                return API.get("/Parent/GetListParentPlayerMaped/");
            },
            getSportsList: function () {
                return API.get("/SportsType");
            },

            setChildsAndSportsInStorage: function (data) {
                if (data && data.length > 0) {
                    var defaultChildAndSport = null;
                    localStorage['_ChildList'] = JSON.stringify(data);
                    defaultChildAndSport = data[0];
                    if (defaultChildAndSport !== null) {
                        localStorage['_SelectedChlidName'] = defaultChildAndSport.PlayerFullName;
                        localStorage['_SelectedChlidUserId'] = defaultChildAndSport.UserId;
                        if (defaultChildAndSport.SPORTSLIST.length > 0) {
                            localStorage._SportsList = JSON.stringify(defaultChildAndSport.SPORTSLIST);
                            localStorage['_SelectedSportsId'] = defaultChildAndSport.SPORTSLIST[0].SportsId;
                            localStorage['_SelectedSportsName'] = defaultChildAndSport.SPORTSLIST[0].SportsName;
                        }
                    }
                }
            },

            setChildsListAndSportsListInStorage: function (data) {
                if (data && data.length > 0) {
                    var defaultChildAndSport = null;
                    localStorage['_ChildList'] = JSON.stringify(data);

                    defaultChildAndSport = global.getMatchedPropertyByProperty(data, 'UserId', localStorage['_SelectedChlidUserId'], null);
                    //alert(JSON.stringify(defaultChildAndSport));

                    if (defaultChildAndSport !== null) {
                        if (defaultChildAndSport.SPORTSLIST.length > 0) {
                            localStorage._SportsList = JSON.stringify(defaultChildAndSport.SPORTSLIST);
                        }
                    }
                }
            },

            //setDefaultChildsInStorage: function (data) {
            //    if (data && data.length > 0) {
            //        localStorage['_ChildList'] = JSON.stringify(data);
            //        localStorage['_SelectedChlidName'] = data[0].PlayerFullName;
            //        localStorage['_SelectedChlidUserId'] = data[0].UserId;
            //    }
            //},
            //setDefaultSportsInStorage: function (data) {
            //    if (data && data.length > 0) {
            //        localStorage._SportsList = JSON.stringify(data);
            //        localStorage['_SelectedSportsId'] = data[0].SportsId;
            //        localStorage['_SelectedSportsName'] = data[0].SportsName;
            //    }
            //},

            refreshChildsInStorage: function (data, isSetDefault) {
                if (data && data.length > 0) {
                    localStorage['_ChildList'] = JSON.stringify(data);
                    if (!localStorage['_SelectedChlidUserId']) {
                        var childList = JSON.parse(localStorage['_ChildList']);
                        localStorage['_SelectedChlidName'] = childList[0].UserFullName;
                        localStorage['_SelectedChlidUserId'] = childList[0].UserId;
                    }
                } else {
                    localStorage.removeItem('_ChildList');
                    localStorage.removeItem('_SelectedChlidName');
                    localStorage.removeItem('_SelectedChlidUserId');
                }
            }

        };
        return service;
    }]);

    // For browsers that do not support FileAPI, FileReader
    app.factory('FileReaderJS', ['$q', 'blockUI', function ($q, blockUI) {

        /*
            fileService => $upload angular service 
            file => file element
            scope => current scope
            field => scope field to be used for base64String storage
        */
        var commonBlock = blockUI.instances.get('commonBlockUI');
        return {
            convertToBase64String: function (fileService, file, scope, field) {

                commonBlock.start('Loading..');
                fileService.upload({
                    url: apiURL + "/Values/GetBase64FromImage", // api call
                    method: "POST",
                    file: file
                }).success(function (data) {
                    scope[field] = "data:image/png;base64," + data;
                    commonBlock.stop();
                }).error(function (data) {
                    commonBlock.stop();
                    alert('File not supported.');
                });
            }
        };
    }]);

    //use this if img is not found and want to set default img
    app.directive('onErrorSrc', [function () {
        return {
            link: function (scope, element, attrs) {

                //scope.$watch(function () {
                //    return attrs['ngSrc'];
                //}, function (value) {
                //    if (!value) {
                //        element.attr('src', attrs.onErrorSrc);
                //    }
                //});

                element.bind('error', function () {
                    if (attrs.src !== attrs.onErrorSrc) {
                        element.attr('src', attrs.onErrorSrc);
                    }
                });
            }
        }
    }]);

    app.directive('ngMultiSelect', [function () {
        return {
            link: function (scope, element, attrs) {
                element.bind('click', function () {
                    element.html('You clicked me!');
                });
            }
        }
    }]);

    app.factory('dialogService', ['$q', function ($q) {

        function showDialog(title, message, forSeries) {
            var deferred = $q.defer();

            var html =
                '<div id="myDialogWindow"> ' +
                ' <div style="text-align: center; width:100%"> ' +
                '   <div style="margin:10px 0 15px 0">' + message + '</div> ';

            if (forSeries === true) {
                html += '<button class="k-button k-primary" id="deleteAllSeriesButton"">Delete All Series</button>';
            };

            html +=
                '   <button class="k-button k-primary" id="yesButton">Yes</button> ' +
                '   <button class="k-button" id="noButton"">No</button> ' +
                '   </div> ' +
                '</div> ';

            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });

            var dialog = windowDiv.data("kendoWindow");

            $('#yesButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve();
            });

            if (forSeries === true) {
                $('#deleteAllSeriesButton').click(function (e) {
                    dialog.close();
                    $('#myDialogWindow').remove();
                    deferred.resolve(forSeries);
                });
            }

            $('#noButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.reject();
            });

            dialog.center();
            dialog.open();

            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;

            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });

            }, 100);
            return deferred.promise;
        };

        return { showDialog: showDialog };

    }]);

    app.factory('customDialogService', ['$q', function ($q) {

        function showDialog(title, msg, options) {
            var deferred = $q.defer();

            options = options || {};
            options = {
                YesLabel: global.replaceNullOrUndefined(options.YesLabel, "Yes"),
                NoLabel: global.replaceNullOrUndefined(options.NoLabel, "No"),
                ShowTextArea: global.replaceNullOrUndefined(options.ShowTextArea, false),
                AllSeriesLabel: global.replaceNullOrUndefined(options.AllSeriesLabel, "Delete All Series"),
                ShowAllSeriesButton: global.replaceNullOrUndefined(options.ShowAllSeriesButton, false),
                HideYesButton: global.replaceNullOrUndefined(options.HideYesButton, false),
                ShowTextbox: global.replaceNullOrUndefined(options.ShowTextbox, false),
                TextboxValue: global.replaceNullOrUndefined(options.TextboxValue, "")
            };

            var html =
                '<div id="myDialogWindow" style="max-height: 700px; overflow-y:scroll;"> ' +
                ' <div style="text-align: center; width:100%"> ' +
                '   <div style="margin:0 0 15px 0">' + msg + '</div> ';

            if (options.ShowTextbox === true) {
                html += '<div><input class="form-control" id="cds-textbox" value="' + options.TextboxValue + '" /></div>';
            };

            if (options.ShowTextArea === true) {
                html += '<div><textarea name="remarks" class="form-control" rows="3" id="cds-additional-msg" placeholder="Enter your message"></textarea></div>';
            };

            if (options.ShowAllSeriesButton === true) {
                html += '<button class="k-button k-primary" id="deleteAllSeriesButton"">' + options.AllSeriesLabel + '</button>';
            };

            if (options.HideYesButton !== true) {
                html += '<button class="k-button k-primary" id="yesButton">' + options.YesLabel + '</button> ';
            }

            html += '       <button class="k-button" id="noButton">' + options.NoLabel + '</button> ' +
                '   </div> ' +
                '</div> ';

            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });

            var dialog = windowDiv.data("kendoWindow");

            $('#yesButton').click(function (e) {
                dialog.close();
                if (options.ShowTextArea && options.ShowTextbox) {
                    deferred.resolve($('#cds-additional-msg').val(), $('#cds-textbox').val());
                }
                else if (options.ShowTextArea) {
                    deferred.resolve($('#cds-additional-msg').val());
                }
                else if (options.ShowTextbox) {
                    deferred.resolve($('#cds-textbox').val());
                }
                else {
                    deferred.resolve();
                }
                $('#myDialogWindow').remove();
            });

            $('#noButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.reject();
            });

            if (options.ShowAllSeriesButton === true) {
                $('#deleteAllSeriesButton').click(function (e) {
                    dialog.close();
                    $('#myDialogWindow').remove();
                    deferred.resolve(true);
                });
            }

            dialog.center();
            dialog.open();

            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;

            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });

            }, 100);
            return deferred.promise;
        };

        return { showDialog: showDialog };

    }]);

    app.factory('alertService', ['$q', function ($q) {

        function showDialog(title, message) {
            var deferred = $q.defer();

            var html =
                '<div id="myDialogWindow"> ' +
                '   <div style="text-align: center; width:100%"> ' +
                '       <div style="margin:10px 0 15px 0">' + message + '</div> ' +
                '       <button class="k-button k-primary" id="okButton">OK</button> ' +
                '   </div> ' +
                '</div> ';

            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                actions: []
            });

            var dialog = windowDiv.data("kendoWindow");

            $('#okButton').click(function (e) {
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve();
            });

            dialog.center();
            dialog.open();

            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;

            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });

            }, 100);
            return deferred.promise;
        };

        return { showDialog: showDialog };

    }]);

    app.factory('seriesIndividualDialogService', ['$q', function ($q) {

        function showDialog(title, message) {

            var isEdit = false;
            var deferred = $q.defer();

            var html =
                '<div id="myDialogWindow"> ' +
                ' <div style="text-align: center; width:100%"> ' +
                '   <div style="margin:10px 0 15px 0">' + message + '</div> ' +
                '   <div style="border-top:1px solid #e6e6e6">' +
                '   <button class="k-button" id="noButton" style="background: #f0ad4e !important;color:#fff !important">Edit current occurence</button> ' +
                '   <button class="k-button k-primary" id="yesButton" style="background: #f0ad4e !important;color:#fff !important">Edit the series</button> ' +
                '   </div>' +
                '   </div> ' +
                '</div> ';

            $('body').append(html);
            var windowDiv = $('#myDialogWindow');
            windowDiv.kendoWindow({
                width: "500px !important",
                title: title,
                modal: true,
                visible: false,
                draggable: false,
                resizable: false,
                //actions: [],
                actions: ["Close"],
                close: function (e) {
                    if (isEdit) {
                        return;
                    }
                    setTimeout(function () {
                        $(".k-overlay").remove();



                        $('#myDialogWindow').remove();
                        $('.k-popup-edit-form.k-scheduler-edit-form.k-window-content.k-content').remove();
                        //  $('span.k-i-close').click();
                        location.reload();
                        //$('k-icon k-i-close')
                        // console.log('here');
                        //  seriesIndividualDialogService

                    }, 100);
                }
            });

            var dialog = windowDiv.data("kendoWindow");

            $('#yesButton').click(function (e) {
                isEdit = true;
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.resolve();
            });

            $('#noButton').click(function (e) {
                isEdit = true;
                dialog.close();
                $('#myDialogWindow').remove();
                deferred.reject();
            });

            dialog.center();
            dialog.open();

            //for the indexing of the dialouge pop up
            var prevOpenedSliderId = global.openedSliderQue[global.openedSliderQue.length - 1];
            var zIndexVal = $(prevOpenedSliderId).css('z-index');
            zIndexVal = parseInt(zIndexVal) + 5;

            setTimeout(function () {
                $('.k-overlay').css({ 'z-index': zIndexVal - 1 })
                $('.k-overlay + .k-widget.k-window').css({ 'z-index': zIndexVal });

            }, 100);
            return deferred.promise;
        };

        return { showDialog: showDialog };

    }]);

    app.filter('age', [function () {
        return function (input, current) {
            // This syntax is usable in this case
            // NaN || {whatever} evaluates to {whatever}
            current = Date.parse(current) || Date.now();

            // Difference in milliseconds
            var ageDiffMs = current - new Date(input).getTime();
            var ageDate = new Date(ageDiffMs);

            return Math.abs(ageDate.getUTCFullYear() - 1970);
        };
    }]);

    app.factory('FileService', ['$http', 'inform', function ($http, inform) {

        var downloadFile = function (url, filename) {

            var dwnloadMsg = inform.add("Downloading..", { "type": "info", "ttl": 0, "html": true });

            $http({
                method: 'GET',
                cache: false,
                url: apiURL + url,
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8',
                    'Authorization': 'bearer ' + localStorage._Token
                }

            }).success(function (data, status) {
                var contentType = 'application/octet-stream';
                var success = false;
                try {

                    var blob = new Blob([data], { type: contentType });
                    if (navigator.msSaveBlob)
                        navigator.msSaveBlob(blob, filename);
                    else {
                        // Try using other saveBlob implementations, if available
                        var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                        if (saveBlob === undefined) throw "Not supported";
                        saveBlob(blob, filename);
                    }

                    success = true;
                } catch (ex) {
                    // console.log("Method failed with the following exception:");
                    // console.log(ex);
                }

                if (!success) {
                    var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                    if (urlCreator) {
                        // Try to use a download link
                        var link = document.createElement('a');
                        if ('download' in link) {
                            // Try to simulate a click
                            try {
                                // Prepare a  URL
                                var blob = new Blob([data], { type: contentType });
                                var url = urlCreator.createObjectURL(blob);
                                link.setAttribute('href', url);
                                // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                link.setAttribute("download", filename);
                                // Simulate clicking the download link
                                var event = document.createEvent('MouseEvents');
                                event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                link.dispatchEvent(event);
                                success = true;

                            } catch (ex) {
                                console.log("Download link method with simulated click failed with the following exception:");
                                console.log(ex);
                            }
                        }

                        if (!success) {
                            // Fallback to window.location method
                            try {
                                // Use application/octet-stream when using window.location to force download                        
                                var blob = new Blob([data], { type: "application/octet-stream" });
                                var url = urlCreator.createObjectURL(blob);
                                window.location = url;
                                success = true;
                            } catch (ex) {
                                console.log("Download link method with window.location failed with the following exception:");
                                console.log(ex);
                            }
                        }

                    }
                }
                if (!success) {
                    // Fallback to window.open method
                    console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                    window.open(baseURL, '_blank', '');
                }

                inform.remove(dwnloadMsg);

            }).error(function (data, status) {
                inform.remove(dwnloadMsg);
                inform.add("Could not download the file.", { "type": "danger", "ttl": 3000, "html": true });
                console.log("Request failed with status: " + status);
            });
        };
        return { download: downloadFile };
    }]);

    //use for resize problem of the scheduler's event popup
    app.filter('replacecolon', [function () {
        return function (input) {
            return input.split(":").join('');
        };
    }]);

    app.directive("ngIncludePartial", ["$compile", "PPN_APP_VERSION", function ($compile, PPN_APP_VERSION) {
        return {
            link: function (scope, element, attrs) {

                var html = "<div ng-include src=\"'" + attrs.src + '?v=' + PPN_APP_VERSION.FileVersion + "'\"></div>";
                element.replaceWith($compile(html)(scope));
            }
        };
    }]);


    app.directive("secToHrMinSec", ["$compile", function ($compile) {
        return {
            link: function (scope, element, attrs) {
                var seconds = attrs.seconds;

                try {
                    if (typeof seconds === "string" && seconds.indexOf("minutes") > -1 && seconds.length < 15) {
                        seconds = parseInt(seconds.substring(0, seconds.indexOf("minutes")).trim()) * 60;
                        //console.log(seconds);
                    }
                } catch (e) {
                    console.log(e);
                }
                if (!seconds) return;
                var days = Math.floor(seconds / 86400);
                var hours = Math.floor((seconds % 86400) / 3600);
                var mins = Math.floor(((seconds % 86400) % 3600) / 60);
                var secs = ((seconds % 86400) % 3600) % 60;
                var hms = (days > 0 ? days + ' d ' : '') + (hours > 0 ? hours + (hours == 1 ? ' hr ' : ' hrs ') : '') + (mins > 0 ? mins + (mins == 1 ? ' min ' : ' mins ') : '') + (secs > 0 ? secs + (secs == 1 ? ' sec ' : ' secs ') : '');
                var html = "<span>" + hms + "</span>";

                element.replaceWith($compile(html)(scope));
            }
        };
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
        };
    }]);

    app.directive('yearOptions', ['$compile', function ($compile) {
        var htmlTemp = '';
        var getOptionsTemplate = function (startYear, endYear) {
            var htmlTemp = '';
            for (var i = parseInt(startYear); i <= parseInt(endYear); i++) {
                htmlTemp += '<option value=' + i + '>' + i + '</option>';
            }
            return htmlTemp;
        };

        return {
            restrict: 'A',
            link: function ($scope, element, attrs) {
                var template = getOptionsTemplate(attrs.startYear, attrs.endYear);
                element.html(template);
                $compile(element.contents())($scope);
            }
        };
    }]);

    //override default $exceptionHandler
    app.factory('$exceptionHandler', ['$log', function ($log) {
        return function customExceptionHandler(exception, cause) {
            //encode to omit http post exception
            global.logErrorsToBackend(encodeURI(exception.toString() + " |||| " + cause + " |||| url:" + location.href + " |||| User: " + localStorage._UserId));
            $log.error(exception, cause);
        };
    }]);

    app.filter('phoneNumber', [function () {
        return function (input) {
            return global.getFormattedPhoneNumber(input);
        };
    }]);

    app.filter('currencyFormat', [function () {
        return function (input, symbol) {
            if (isNaN(input)) {
                return input;
            } else {
                var symbol = symbol || '$';
                if (input >= 0) {
                    return symbol + input;
                }
                else {
                    return '-' + symbol + (input * -1);
                }
            }
        }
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

    app.filter('sumOf', [function () {
        return function (data, key) {
            if (angular.isUndefined(data) && angular.isUndefined(key))
                return 0;
            var sum = 0;
            angular.forEach(data, function (value) {
                sum = sum + parseFloat(value[key]);
            });
            return sum;
        };
    }]);

    app.filter('sumOfWitTwoDecimalPlaces', [function () {
        return function (data, key) {
            if (angular.isUndefined(data) && angular.isUndefined(key))
                return 0;
            var sum = 0;
            angular.forEach(data, function (value) {
                sum = sum + parseFloat(value[key]);
            });
            return sum.toFixed(2);
        };
    }]);

    app.filter('averageOfSets', [function () {
        return function (data, key) {
            if (angular.isUndefined(data) && angular.isUndefined(key)) {
                return "";
            }
            var sum = 0.00, avg = 0.00, count = 0;
            angular.forEach(data, function (value) {
                if (value[key]) {
                    sum = sum + parseFloat(value[key]);
                    count++;
                }
            });
            if (count === 0) {
                return "";
            }
            return sum / count;
        };
    }]);

    app.directive('coachlicensetrial', [function () {
        return {
            restrict: 'A',
            //replace: true,
            //template: '<div style="position: fixed;top:0;left:0;height:50px;width: auto;background-color: BLACK;color: WHITE;">Your license will expire in 10 days</div>',
            link: function (scope, elem, attrs) {

                if (localStorage['_UserType'] === 'Coach') {
                    var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', localStorage['_OrgId'], null);
                    //  console.log(JSON.stringify(org));
                    if (org && org.HasTrialVersion) {
                        //localStorage['_DaysLeft'] = org['TrialRemainingDays'];
                        $('.trialDays').html(org['TrialRemainingDays']);
                        elem.show();
                    }
                    else {
                        elem.hide();
                    }
                }
                else {
                    elem.hide();
                }
            }
        }
    }]);

    app.directive('eventDateView', [function () {
        return {
            restrict: "AE",
            scope: {
                startdate: "=",
                enddate: "=",
                alldayflag: "=",
                timezone: "@",
                timezoneshort: "@"
            },
            replace: false,
            template:
                '<!-- for single day event -->' +
                '<span ng-if="(startdate | date: \'MM/dd/yyyy\': \'UTC\') == (enddate | date: \'MM/dd/yyyy\' : \'UTC\')">' +
                '<span>{{startdate | date:\'EEE MMM dd, yyyy\' : \'UTC\'}}</span>' +
                '<span ng-if="alldayflag != true"> {{startdate | date:\'h:mm a\' : \'UTC\'}} - {{enddate | date:\'h:mm a\' : \'UTC\'}}</span>' +
                '</span>' +
                '<!-- for multi day event -->' +
                '<span ng-if="(startdate | date: \'MM/dd/yyyy\' : \'UTC\') != (enddate | date: \'MM/dd/yyyy\' : \'UTC\')">' +
                '<span ng-if="alldayflag == true">{{startdate | date:\'EEE MMM dd, yyyy\' : \'UTC\'}} - {{enddate | date:\'EEE MMM dd, yyyy\' : \'UTC\'}}</span>' +
                '<span ng-if="alldayflag != true">{{startdate | date:\'EEE MMM dd, yyyy h:mm a\' : \'UTC\'}} - {{enddate | date:\'EEE MMM dd, yyyy h:mm a\' : \'UTC\'}}</span>' +
                '</span>' +
                '<span title="{{timezone}}"> ({{timezoneshort}})</span>'
        }

    }]);

    $(window).resize(function () {
        var winHeight = $(window).height();
        $('.km-pane-wrapper').css({ 'height': winHeight });

    });

    // contains services to get global/localStorage variables
    app.service('localStorageService', ['$timeout', function ($timeout) {

        this.getUserType = function () {
            return localStorage["_UserType"] ? localStorage["_UserType"].toLowerCase() : "";
        },

            this.getOrgId = function () {
                return (localStorage["_OrgId"] && localStorage["_OrgId"] !== '0') ? parseInt(localStorage["_OrgId"]) : 0;
            },

            this.getCurrentSport = function () {
                var sport = { SportsId: 0, SportsName: "" };
                if (this.getUserType() === "coach") {
                    if (localStorage["_OrgSportsId"] && localStorage["_OrgSportsId"] !== '0') {
                        sport = {
                            SportsId: localStorage["_OrgSportsId"],
                            SportsName: localStorage["_OrgSportsName"] ? localStorage["_OrgSportsName"].toLowerCase() : ""
                        };
                    }
                }
                else if (this.getUserType() === "player") {
                    if (localStorage["_SelectedSportsId"] && localStorage["_SelectedSportsId"] !== '0') {
                        sport = {
                            SportsId: localStorage["_SelectedSportsId"],
                            SportsName: localStorage["_SelectedSportsName"] ? localStorage["_SelectedSportsName"].toLowerCase() : ""
                        };
                    }
                }
                return sport;
            },

            this.getUserToken = function () {
                return localStorage["_Token"] ? localStorage["_Token"] : "";
            },

            this.userId = localStorage["_UserId"] ? localStorage["_UserId"] : "",

            this.getSeasonId = function () {
                return (localStorage["_OrgSeasonId"] && localStorage["_OrgSeasonId"] !== '0') ? parseInt(localStorage["_OrgSeasonId"]) : 0;
            },

            this.getOrgUserRoleJson = function () {
                return JSON.parse(localStorage._Roles)["ROLELIST"];
            },

            this.getCurrentOrg = function () {
                return global.getMatchedPropertyByProperty(this.getOrgUserRoleJson(), 'OrganizationId', this.getOrgId(), null);
            },

            this.myFullName = function () {
                return (localStorage['_FirstName'] ? localStorage['_FirstName'] : "") + ' ' + (localStorage['_LastName'] ? localStorage['_LastName'] : "");
            },

            this.isOrgAdmin = function (orgId) {
                return (global.getMatchedPropertyByProperty(this.getOrgUserRoleJson(), 'OrganizationId', orgId, 'RoleName') === 'Org_Admin');
            },

            this.getMyCoachId = function () {
                return global.getMatchedPropertyByProperty(this.getOrgUserRoleJson(), 'OrganizationId', this.getOrgId(), 'CoachId');
            },

            this.getMyLicenseType = localStorage._LicenseType ? localStorage._LicenseType : "";

        this.getSelectdChildUserId = function () {
            return (localStorage["_SelectedChlidUserId"] && localStorage["_SelectedChlidUserId"] !== '0') ? parseInt(localStorage["_SelectedChlidUserId"]) : 0;
        },
            this.getSelectedChildSportsId = function () {
                return (localStorage["_SelectedSportsId"] && localStorage["_SelectedSportsId"] !== '0') ? parseInt(localStorage["_SelectedSportsId"]) : 0;
            }

    }]);

    app.filter('timespan', [function () {
        // formats time 08:00:00 to 08:00 AM
        return function (time, format) {
            if (!time) return "";
            if (!format) format = "hh:mm A";
            try {
                return moment.utc("2017-01-01T" + time + "Z").format(format);
            } catch (e) {
                return time;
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

    app.directive('resizeSrcbase', function () {
        return {
            restrict: 'A',
            link: function (scope, elem, attrs) {
                setTimeout(function () {
                    var timeStr = "?dt=" + (new Date).getTime().toString();
                    if (attrs.srcimage && attrs.resizewidth && attrs.resizeheight) {
                        var imgUrl = apiBaseURL + '/ImageCrop/Index?filename=' + attrs.srcimage + '&w=' + attrs.resizewidth + '&h=' + attrs.resizeheight + timeStr;
                        elem.attr('src', imgUrl);
                    } else {
                        elem.attr('src', "");
                    }
                }, 500);
            }
        };
    });

    app.constant("DefaultFilePathService", {
        PpnLogoBgWhite: baseURL + "/Content/assets/images/ppn/logo-invert.png",
        DummyOrgLogo: baseURL + "/Content/images/dummy-org-img.jpg"
    });

    app.controller('HelpPageCtrl', ['$scope', 'API', function ($scope, API) {
        window.document.title = "Help Contents";
        $scope._helpList = [];
        $scope._currentTopic = {};
        $scope._helpSearch = '';
        var getHelpList = function () {
            API.get('/CommonLookup/GetHelpContent').then(function (data) {
                if (data && data.length) {
                    $scope._helpList = data;
                    $scope.getHelpContent($scope._helpList[0].Id);
                }
                else {
                    $scope._helpList = [];
                }
            });
        }
        getHelpList();
        $scope.getHelpContent = function (id) {
            if (!$scope._helpList || !$scope._helpList.length) {
                $scope._currentTopic = {};
                return;
            }
            var obj = global.getMatchedPropertyByProperty($scope._helpList, 'Id', id, null);
            if (obj.FileUrl && obj.FileUrl.length && obj.FileUrl.indexOf('http://') < 0) {
                obj.FileUrl = apiBaseURL + obj.FileUrl;
            }
            $scope._currentTopic = obj;
            callFancyBox();
        }
        callFancyBox();
        function callFancyBox() {
            setTimeout(function () {
                $(".helpVideo").click(function () {
                    var targetUrl = $(this).attr('href');
                    if (targetUrl.indexOf('youtube')) {
                        $.fancybox({
                            'padding': 0,
                            'autoScale': false,
                            'transitionIn': 'none',
                            'transitionOut': 'none',
                            'title': this.title,
                            'width': 640,
                            'height': 385,
                            'href': this.href.replace(new RegExp("watch\\?v=", "i"), 'v/'),
                            'type': 'swf',
                            'swf': {
                                'wmode': 'transparent',
                                'allowfullscreen': 'true'
                            }
                        });
                        return false;

                    }


                });
            }, 1000);

        }


    }]);


    app.controller('RosterReloadCtrl', ['$scope', 'API', '$location', function ($scope, API, $location) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        var _sportsID = 0;
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = localStorage._OrgSportsId;
        }
       var path = $location.search();

        $scope._seasonTeamList = [];
        var requestData = {
            Page: 1,
            PageSize: 500,
            OrganizationId: _orgId,
            SeasonId: path.seasonId
        };

        setTimeout(function () {
            API.getWithParams('/organization/getorgseasonteams', requestData, { ShowLoader: true }).then(function (data) {
                if (data.Data !== undefined && data.Data !== null) {
                    //console.log(JSON.stringify(data.Data));
                    angular.forEach(data.Data.SeasonTeamList, function (item, key) {
                        if (item.CanEdit) {
                            $scope._seasonTeamList.push(item);
                        }
                    });
                    $scope._selectedSeasonTeamId = parseInt(path.seasonTeamId);
                }
            });
        }, 500);

        var replaceUrlParam = function (url, paramName, paramValue) {
            var pattern = new RegExp('(\\?|\\&)(' + paramName + '=).*?(&|$)')
            var newUrl = url
            if (url.search(pattern) >= 0) {
                newUrl = url.replace(pattern, '$1$2' + paramValue + '$3');
            }
            else {
                newUrl = newUrl + (newUrl.indexOf('?') > 0 ? '&' : '?') + paramName + '=' + paramValue
            }
            return newUrl
        }

        $scope.getSelectedSeasonId = function (val) {

            var href = window.location.href;
            var url = replaceUrlParam(href, 'seasonTeamId', val);
            window.location.href = url;
            location.reload();
        };


    }]);

    //function replaceUrlParam(url, paramName, paramValue) {
    //    var pattern = new RegExp('(\\?|\\&)(' + paramName + '=).*?(&|$)')
    //    var newUrl = url
    //    if (url.search(pattern) >= 0) {
    //        newUrl = url.replace(pattern, '$1$2' + paramValue + '$3');
    //    }
    //    else {
    //        newUrl = newUrl + (newUrl.indexOf('?') > 0 ? '&' : '?') + paramName + '=' + paramValue
    //    }
    //    return newUrl
    //}

})();

