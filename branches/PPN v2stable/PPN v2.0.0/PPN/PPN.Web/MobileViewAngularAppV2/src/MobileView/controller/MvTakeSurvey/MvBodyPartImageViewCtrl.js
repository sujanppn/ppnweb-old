(function (module) {
    module.controller('MvBodyPartImageViewCtrl', ['$scope', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService', '$compile',
        function ($scope, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService, $compile) {

            $scope.vm = {};

            $scope._selectedQtnIdForBodyParts = 0;

            $scope._bodyPartQuesAnsModel = {
                BodyPartName: '',
                BodyPainTypeId: '',
                BodyPainTypeName: '',
                Severity: 1,
                DisplayName: '',
            };

            // default data
            var bodyPartSelectedList = [
                { "Name": "leftchest", "BodyPartId": 4, "DisplayName": "Left Chest", "BodyPainTypeName": "soreness", "BodyPainTypeId": 2, "Severity": 3 }
            ];

            $scope.Range = function (start, end) {
                var result = [];
                for (var i = start; i <= end; i++) {
                    result.push(i);
                }
                return result;
            };

            $scope.vm.getBodyTypePainLookup = function () {

                API.get('/CommonLookup/GetGeneralLookupJSON/BODYPAINTYPE', { ShowLoader: true }).then(function (data) {
                    $scope.bodyPainType = data.BODYPAINTYPE;
                    var htmlBodyType = '<div class="btn-group testHtml" id="surveyBodyPainTypeWrap" ng-model="vm._bodyPartQuesAnsModl.bodyPainTypeId" bs-radio-group >';
                    angular.forEach($scope.bodyPainType, function (item, $index) {
                        htmlBodyType += '<button class="btn surveyBodyPainTypeItem" ng-click="vm.getPainType(' + item.Id + ')">' + item.Value + '</button>';
                    });
                    htmlBodyType += '</div>';

                    $("#bodyPainTypeId").html("").append(htmlBodyType);
                    $compile($("#bodyPainTypeId").contents())($scope);

                });
            };


            var init_bodyPartQuesAnsModl = function () {
                $scope._bodyPartQuesAnsModel = {
                    BodyPartName: '',
                    BodyPainTypeId: '',
                    BodyPainTypeName: '',
                    Severity: 1,
                    DisplayName: '',
                };
            };

            $scope.vm.getPainType = function (painTypeId) {
                $scope._bodyPartQuesAnsModel.BodyPainTypeId = painTypeId;
            };

            $scope.vm.setBodyPartsPushItem = function () {
                bodyPartSelectedList.push({
                    Name: $scope._bodyPartQuesAnsModel.BodyPartName,
                    DisplayName: global.getMatchedPropertyByProperty($scope.vm.bodyparts, 'LookupName', $scope._bodyPartQuesAnsModel.BodyPartName, 'Value'),
                    BodyPartId: global.getMatchedPropertyByProperty($scope.vm.bodyparts, 'LookupName', $scope._bodyPartQuesAnsModel.BodyPartName, 'Id'),
                    BodyPainTypeName: global.getMatchedPropertyByProperty($scope.bodyPainType, 'Id', $scope._bodyPartQuesAnsModel.BodyPainTypeId, 'Value'),
                    BodyPainTypeId: $scope._bodyPartQuesAnsModel.BodyPainTypeId,
                    Severity: $scope._bodyPartQuesAnsModel.Severity
                });
                //console.log(JSON.stringify(bodyPartSelectedList));
                $scope._setDefaultBodyPartColors();
            };


            $scope.vm.getBodyPartPainseverity = function () {
                $scope.vm.setBodyPartsPushItem();
            };


            //call from outer scope BodyPartSlider.html
            $scope.OpenbodyPartsQuesAnsSlider = function (e) {

                //vm._bodyPartQuesAnsModl.bodyPartName = e.key;
                //namebishape = e.key;
                //vm._bodyPartQuesAnsModl.DisplayName = global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', e.key, 'Value');
                //vm.getBodyTypePainLookup();
                //initSlider.callSlider('#BodyPartsQuesAnsSlider');


                init_bodyPartQuesAnsModl();
                var bodyPartName = e.key;
                $scope._bodyPartQuesAnsModel.BodyPartName = bodyPartName;
                $scope._bodyPartQuesAnsModel.DisplayName = global.getMatchedPropertyByProperty($scope.vm.bodyparts, 'LookupName', e.key, 'Value');
                $scope.vm.getBodyTypePainLookup();
                //console.log(JSON.stringify($scope._bodyPartQuesAnsModel));
                initSlider.callSlider('#BodyPartsQuesAnsSlider');
            };


            var getBodyPartList = function () {
                API.get('/ActivityBuilder/GetBodyParts', { ShowLoader: true }).then(function (data) {
                    if (data) {
                        $scope.vm.bodyparts = data;
                    }
                });
            }; getBodyPartList();

            $scope.vm.imageType = 'F';

            $scope._setDefaultBodyPartColors = function () {

                var img = $('.bp_img');
                $('area').mapster('set', false);

                var bp = bodyPartSelectedList;

                //console.log();

                if (bp && bp.length) {
                    for (var i = 0; i < bp.length; i++) {

                        var pbtName = bp[i].BodyPainTypeName.toLowerCase();
                        if (pbtName == 'pain') {
                            var redmodel = { "fillColor": "ff3420" };
                            img.mapster('set', true, bp[i].Name, redmodel);
                        }

                        if (bp[i].BodyPainTypeName == 'soreness' || bp[i].BodyPainTypeName == 'Soreness') {
                            var yellomodel = { "fillColor": "ffff00" };
                            img.mapster('set', true, bp[i].Name, yellomodel);
                        }

                        if (bp[i].BodyPainTypeName == 'tightness' || bp[i].BodyPainTypeName == 'Tightness') {
                            var bluemodel = { "fillColor": "0000ff" };
                            img.mapster('set', true, bp[i].Name, bluemodel);
                        }
                    }
                }
            };

            $timeout(function () {
                $scope._setDefaultBodyPartColors();
            }, 500);

            $scope.removeItemFormPushedArray = function (e) {
                var Index = 0;
                angular.forEach(bodyPartSelectedList, function (item, $index) {
                    if (item.Name == e.key) {
                        Index = $index;
                    }
                });
                bodyPartSelectedList.splice(Index, 1);
            };

            $scope.vm.getSideImageValue = function (val) {
                $scope.vm.imageType = val;
            };

        }]);

})(angular.module('MobileViewModule'));