(function (module) {
    
    module.controller('EventAttendeesPrintCtrl', ['$scope', 'API', 'SchedulerService', 'localStorageService', '$location',
        function ($scope, API, SchedulerService, localStorageService, $location) {
            
            var _orgId = localStorageService.getOrgId();
            var _sportsID = 0;
            var init = function () {

                window.document.title = "Attendees print";                
                $scope.isOrgAdmin = localStorageService.isOrgAdmin(_orgId);

                $scope.dummyOrgLogoURL = '/Content/assets/images/ppn/logo-invert.png';
                $scope.dummyOrgLogoURLForReadOnly = '/Content/images/dummy-org-img.jpg';
                $scope.defaultProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
                
                $scope._sportsName = '';
                if (localStorage._UserType == 'Coach') {
                    $scope.isCoach = true;
                    if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                        _sportsID = localStorage._OrgSportsId;
                        $scope._sportsName = localStorage._OrgSportsName;
                    }
                }

                SchedulerService.getLookupsForCoach($scope);
            };


            if (location.href.indexOf("eventattendeesprint") > -1) {
                var params = $location.search();
                $scope._signUpRequired = {
                    EventMetaId: params.eid
                };
                init();
                $scope.showWhoAreSigning({ print: true });
                
            }
            
        }]);

})(angular.module('AdminCoachModuleSPA'));