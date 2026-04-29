using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Data.Entity.Validation;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class VITRITUYENDUNGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- HÀM KIỂM TRA QUYỀN ---
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // GET: VITRITUYENDUNGs
        public ActionResult Index()
        {
            try
            {
                var viTriList = db.VITRITUYENDUNGs.Include(v => v.UNGVIENs).ToList();
                return View(viTriList);
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể tải danh sách vị trí tuyển dụng: " + ex.Message;
                return View(new List<VITRITUYENDUNG>());
            }
        }

        // GET: VITRITUYENDUNGs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            VITRITUYENDUNG vITRITUYENDUNG = db.VITRITUYENDUNGs.Find(id);
            if (vITRITUYENDUNG == null) return HttpNotFound();
            return View(vITRITUYENDUNG);
        }

        // GET: VITRITUYENDUNGs/Create
        public ActionResult Create()
        {
            // CHẶN USER THƯỜNG
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền đăng tin tuyển dụng!";
                return RedirectToAction("Index");
            }

            ViewBag.MA_CHUCVU = new SelectList(db.CHUCVUs, "TENCV", "TENCV");
            var model = new VITRITUYENDUNG
            {
                NGAYDANG = DateTime.Now,
                TRANGTHAI = "Đang tuyển"
            };
            return View(model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAVT,TENVT,MOTA,NGAYDANG,TRANGTHAI,CHITIEU,YEUCAU")] VITRITUYENDUNG vITRITUYENDUNG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.VITRITUYENDUNGs.Add(vITRITUYENDUNG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã đăng tin tuyển dụng mới thành công!";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Không thể tạo mới. Có thể Mã vị trí [" + vITRITUYENDUNG.MAVT + "] đã tồn tại!");
                }
            }

            ViewBag.MA_CHUCVU = new SelectList(db.CHUCVUs, "TENCV", "TENCV");
            return View(vITRITUYENDUNG);
        }

        // GET: VITRITUYENDUNGs/Edit/5
        public ActionResult Edit(string id)
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "User không có quyền sửa thông tin tuyển dụng!";
                return RedirectToAction("Index");
            }

            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            VITRITUYENDUNG vITRITUYENDUNG = db.VITRITUYENDUNGs.Find(id);
            if (vITRITUYENDUNG == null) return HttpNotFound();

            ViewBag.MA_CHUCVU = new SelectList(db.CHUCVUs, "TENCV", "TENCV");
            return View(vITRITUYENDUNG);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAVT,TENVT,MOTA,NGAYDANG,TRANGTHAI,CHITIEU,YEUCAU")] VITRITUYENDUNG vITRITUYENDUNG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(vITRITUYENDUNG).State = EntityState.Modified;
                    db.SaveChanges();
                    TempData["Success"] = "Đã cập nhật vị trí " + vITRITUYENDUNG.TENVT;
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Cập nhật thất bại! Vui lòng kiểm tra lại.");
                }
            }
            ViewBag.MA_CHUCVU = new SelectList(db.CHUCVUs, "TENCV", "TENCV");
            return View(vITRITUYENDUNG);
        }

        // GET: VITRITUYENDUNGs/Delete/5
        public ActionResult Delete(string id)
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới được xóa tin tuyển dụng!";
                return RedirectToAction("Index");
            }

            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            VITRITUYENDUNG vITRITUYENDUNG = db.VITRITUYENDUNGs.Find(id);
            if (vITRITUYENDUNG == null) return HttpNotFound();
            return View(vITRITUYENDUNG);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            try
            {
                VITRITUYENDUNG vITRITUYENDUNG = db.VITRITUYENDUNGs.Find(id);
                if (vITRITUYENDUNG != null)
                {
                    db.VITRITUYENDUNGs.Remove(vITRITUYENDUNG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã xóa vị trí tuyển dụng thành công.";
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể xóa vị trí này vì đã có dữ liệu ứng viên nộp hồ sơ!";
                return RedirectToAction("Index");
            }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}