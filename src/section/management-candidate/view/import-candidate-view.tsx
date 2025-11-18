// ---------------------------------------------------------------------
import FileDropZone from 'components/base/FileDropZone';

const ImportCandidateView = () => {
  return (
    <>
      <FileDropZone
        maxSize={50 * 1024 * 1024}
        onDrop={(acceptedFiles) => {
          console.log({ acceptedFiles });
        }}
        description="รองรับไฟล์ .xlsx, .xls and .csv, ขนาดไฟล์ไม่เกิน is 50 MB"
        accept={{
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': ['.xlsx'],
          'application/vnd.ms-excel': ['.xls'],
          'text/csv': ['.csv'],
        }}
      />
    </>
  );
};

export default ImportCandidateView;
