
(function (module) {

    module.controller('MyPatentsCtrl', ['$scope', 'API', '$http', 'blockUI', 'inform', function ($scope, API, $http, blockUI, inform) {
        $scope._viewModel = {};
        $scope._viewModel.Title = "My Parents";
        $scope._viewModel.ListOfParents = [];
        $scope._saveParentViewModel = {};
        var getParentList = function () {
            $scope._viewModel.ListOfParents = [];
            API.get("/Parent/GetListParentMaped").then(function (data) {
                console.log(data);
                if (data && data.Data) {
                    $scope._viewModel.ListOfParents = data.Data;
                }
            });
        }; getParentList();
        $scope.addParent = function () {
            global.slideModalShow('#AddParentSlider', '.page-header', 'S');
        };
        $scope.saveParentAndSendRequest = function () {
            $scope._saveParentViewModel.RequestFrom = 'player';
            API.post("/Parent/SendRequestToParentByPlayer", $scope._saveParentViewModel).then(function (data) {
                getParentList();
                $scope.AddParentSliderCloseBtn();
            });
        };
        $scope.AddParentSliderCloseBtn = function () {
            global.slideModalShow('#AddParentSlider', '.page-header', 'S');
            $('#AddParentSlider.popupSlide').attr('size', '');
        };
        $scope.AddParentSliderCompExp = function () {
            global.slideModalMinMax('#AddParentSlider', '.page-header', 'S');
        };

    }]);

})(angular.module('PlayerModuleSPA'));

