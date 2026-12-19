

(function (module) {

    module.controller('CoachMyAppCtrl', ['$scope', 'API', function ($scope, API) {


        var _userId = 0;
        if (localStorage['_UserId'] && localStorage['_UserId'] !== '0') {
            _userId = localStorage['_UserId'];
        }

        $scope._CoachMyAppList = [];

        $scope._coachMyApp = {
            Name: '',
            URL: '',
            ImageURL: '',
            UserId: ''
        };

        var GetCoachMyAppList = function () {

            API.get('/organization/GetCoachAPP/' + _userId).then(function (data) {
               
                $scope._CoachMyAppList = [];
                $scope._CoachMyAppList = data.Data;
            });

        }; GetCoachMyAppList();



        $scope.addEditCoachMyAPP = function (coachAppId) {
          
            if (typeof coachAppId != 'undefined' && coachAppId != '' && coachAppId != null && coachAppId != 0 && coachAppId != '0') {
                $scope.Heading = "Edit My App";
                var data = global.getMatchedListByProperty($scope._CoachMyAppList, 'CoachAppId', coachAppId);
                $scope._coachMyApp = data[0];
            } else {
                $scope._coachMyApp = {};
                $scope.Heading = "Add My App";
            }
            global.slideModalShow('#CoachMyAppAddEditSlider', '.page-header', 'S');

        };
       
        $scope._saveCoachMyApp = function () {
            $scope._coachMyApp.UserId = _userId;
            API.post('/organization/SaveCoachhAPP', $scope._coachMyApp).then(function (data) {
                $scope.CoachMyAppAddEditSliderCloseBtn();
                GetCoachMyAppList();
                global.getCoachMyAppList();
                
            });
        };
      
        $scope.deleteCoachMyApp = function (coachAppId) {
            var r = confirm("Are you sure want to delete ?");
            if (r) {
                API.delete('/organization/DeleteCoachAPP/' + coachAppId).then(function (data) {
                    GetCoachMyAppList();                  
                    global.getCoachMyAppList();
                });
            }
        };

        $scope.CoachMyAppAddEditSliderCloseBtn = function () {
            global.slideModalShow('#CoachMyAppAddEditSlider', '.page-header', 'S');
            $('#CoachMyAppAddEditSlider.popupSlide').attr('size', '');
        };

        $scope.CoachMyAppAddEditSliderCompExp = function () {
            global.slideModalMinMax('#CoachMyAppAddEditSlider', '.page-header', 'S');
        };


    }]);

})(angular.module('AdminCoachModuleSPA'));