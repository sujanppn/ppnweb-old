
(function () {

    var app = angular.module('PlayerModuleSPA', [
        'ngRoute',
        'CommonModule',
        'ngSanitize',
        'ngImgCrop',
        'angularFileUpload',
        'inform',
        'showdown',
        'ngAnimate',
        'blockUI',
        'multi-select',
        'mgcrea.ngStrap.button',
        'mgcrea.ngStrap.tooltip',
        'angularMoment',
        'kendo.directives',
        'ui.knob',
        'CommonMyAgendaModule',
        'CommonEventUnSubscribeModule',
        'CoachPublicProfileModule',
        'PlayerPublicProfileModule',
        'ProgramBuilderModule',
        'ProgramExecuteModule',
        'ng-sortable',
        'ProgramEvaluationModule',
        'SurveyModule',
        'ContractModule',
        'SearchModule',
        'OrgPublicProfileModule',
        'credit-cards',
        'youtube-embed',
        'PlayYoutubeVideoModule',
        'ProfileVideoPlay',
        'ProfileImagePreview',
        'PlayerActivityPrintModule',
        'PlayerImageUpload',
        'PlayerProfileVideoUpload',
        'ChatAppModule',
        'HitterHandicapModule',
        'ui.bootstrap.contextMenu',
        'PartnerModule'
    ]);

    var baseUrl = $("base").first().attr("href");
    app.constant('baseUrl', baseUrl);

    app.run(['$http', '$rootScope', '$templateCache', '$timeout', function ($http, $rootScope, $templateCache, $timeout) {

        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;

        //Remove all template cache on load
        //$rootScope.$on('$viewContentLoaded', [function () {
        //    $templateCache.removeAll();
        //}]);
        $rootScope.$on('$routeChangeSuccess', function (e, current, pre) {
            $('#cssmenu').removeClass('open');
            //to avoid overlay in back btn 
            //console.log(21212);
            $('body').removeClass('affix');
            $('.slider-overlay').css({ 'display': 'none' });
            global.openedSliderQue = [];

            // to change coach and player label into teacher and student respectively
            setTimeout(function () {
                global.changeCoachPlayerIntoTeacherStudent();
            }, 2000);

            if (localStorage._RequirePswChange === true || localStorage._RequirePswChange === 'true') {
                $timeout(function () {
                    console.log(current.$$route.originalPath);
                    if (current.$$route.originalPath === '/playerhome/') {
                        $('#change-passwordtrigger').find('a').trigger('click');
                    }
                }, 2000);
            }
        });

        //rootscope variables
        global.rootScopeCommonDefaults($rootScope);

    }]);

    app.directive("ngIncluedPartial", ["$compile", function ($compile) {
        return {

            link: function (scope, element, attrs) {
                var v = global.getCurrentVersion();
                var html = "<div ng-include src=\"'" + attrs.name + '?v=' + v + "'\"></div>";
                element.replaceWith($compile(html)(scope));
            }
        };
    }]);

    app.filter('yesNo', [function () {
        return function (boolean) {
            return boolean ? 'Yes' : 'No';
        };
    }]);

    //Permission service
    app.factory("PermissionService", [function () {

        var permissionJson = [
            {
                PermissionName: "CompletePlayerProfile",
                ModuleName: "PlayerProfile",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "GoalManagement",
                ModuleName: "GoalManagement",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "KPM",
                ModuleName: "KPM",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "MilestoneTracking",
                ModuleName: "MilestoneTracking",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "Biometrics",
                ModuleName: "Biometrics",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "ActivityReport",
                ModuleName: "ActivityReport",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "MessageCompose",
                ModuleName: "Message",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "MessageDraft",
                ModuleName: "Message",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "PlayerActivityLogPrint",
                ModuleName: "PlayerActivityLog",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "PlayerActivityLogPrint",
                ModuleName: "PlayerActivityLog",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            }
        ];

        var defaultPermission = {
            Read: false,
            Create: false,
            Update: false,
            Delete: false
        };

        var checkPermission = function (name, access, config) {
            name = name || "";
            access = access || ["Read", "Create", "Update", "Delete"];

            var hasPermission = false;
            if (localStorage._LicenseType === "playerlicense" || !localStorage._LicenseType) {
                hasPermission = true;
                var permission = global.getMatchedPropertyByProperty(permissionJson, "PermissionName", name, "Permissions") || defaultPermission;
                for (var i = 0; i < access.length; i++) {
                    hasPermission = hasPermission && permission[access[i]];
                }
            }
            else {
                hasPermission = false;
            }
            return hasPermission;
        };

        return {
            hasPermission: checkPermission
        };
    }]);

    //Permission directive
    app.directive("permissionCheck", ['PermissionService', function (PermissionService) {
        return {
            restrict: "A",
            scope: {
                permissionname: "@permissionName",
                access: "@accessType"
            },
            replace: false,
            link: function (scope, elem, attrs) {
                scope.permissionname = scope.permissionname || "";
                scope.access = scope.access || "Read,Create,Update,Delete";
                if (PermissionService.hasPermission(scope.permissionname, scope.access.split(","))) {
                    elem.show();
                }
                else {
                    elem.hide();
                }
            }
        };
    }]);


})();
